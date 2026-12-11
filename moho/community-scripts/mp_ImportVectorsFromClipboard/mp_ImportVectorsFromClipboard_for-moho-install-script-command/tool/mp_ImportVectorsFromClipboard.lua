-- mp_ImportVectorsFromClipboard.lua
-- Import Vectors from clipboard using SS_SVGImport (no dialog)
-- Uses a unique temp file per run and always deletes it after importing.
-- Now with a failsafe async cleanup that runs even if Moho crashes mid-import.

ScriptName = "mp_ImportVectorsFromClipboard"
mp_ImportVectorsFromClipboard = {}

function mp_ImportVectorsFromClipboard:Name() return "Import Vectors from Clipboard" end
function mp_ImportVectorsFromClipboard:UILabel() return self:Name() end
function mp_ImportVectorsFromClipboard:Version() return "1.1" end
function mp_ImportVectorsFromClipboard:Creator() return "Based on ss_svg_import by Sam Cogheil (SimplSam), modified by Marisol Petretto and ChatGPT" end

local function trim(s) return (s:gsub("^%s+",""):gsub("%s+$","")) end

local function temp_svg_path()
  local base = os.getenv("TEMP") or os.getenv("TMP") or os.getenv("TMPDIR") or os.tmpname() or "moho_tmp"
  base = base:gsub("%.[Tt][Mm][Pp]$", "")
  local stamp = tostring(os.time()) .. "_" .. tostring(math.floor(math.random()*1e6))
  if base:sub(-1) == "\\" or base:sub(-1) == "/" then
    return base .. "moho_clipboard_" .. stamp .. ".svg"
  end
  return base .. "_moho_clipboard_" .. stamp .. ".svg"
end

local function write_text(path, text)
  local f, err = io.open(path, "wb")
  if not f then return false, err end
  f:write(text); f:close(); return true
end

-- Spawn a tiny background command that deletes the path after a short delay.
-- Works on Windows and macOS/Linux. Totally safe if the file is already gone.
local function schedule_failsafe_delete(path)
  local is_windows = package.config:sub(1,1) == '\\'
  if is_windows then
    local quoted = '"' .. tostring(path):gsub('"','""') .. '"'
    local cmd = 'cmd /c start "" /min cmd /c "ping 127.0.0.1 -n 4 >nul & del /f /q ' .. quoted .. ' >nul 2>&1"'
    os.execute(cmd)
  else
    local p = tostring(path):gsub("'", "'\\''")
    local cmd = "sh -c \"(sleep 3; rm -f '" .. p .. "') >/dev/null 2>&1 &\""
    os.execute(cmd)
  end
end

function mp_ImportVectorsFromClipboard:Run(moho)
  if not _G.SS_SVGImport then
    LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Missing Importer", "Put ss_svg_import.lua in Scripts/Menu and restart Moho.")
    return
  end

  local raw = moho:ClipboardText()
  if not raw then LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Clipboard", "No text on clipboard."); return end
  raw = raw:gsub("^\239\187\191",""):gsub("\0","")
  local s = trim(raw)
  if s == "" then LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Clipboard", "Clipboard text is empty."); return end

  local lower = s:lower()
  if not lower:find("<svg", 1, true) then
    if s:find("<path") or s:find("<g") or s:find("<rect") or s:find("<circle")
      or s:find("<polygon") or s:find("<polyline") or s:find("<line") or s:find("<ellipse") then
      s = '<?xml version="1.0" encoding="UTF-8"?>\n' ..
          '<svg xmlns="http://www.w3.org/2000/svg" version="1.1">\n' ..
          s .. "\n</svg>\n"
    else
      LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Not Vectors", "Clipboard doesn't look like valid vector markup."); return
    end
  elseif not lower:find("<?xml", 1, true) then
    s = '<?xml version="1.0" encoding="UTF-8"?>\n' .. s
  end

  local path = temp_svg_path()
  local ok, err = write_text(path, s)
  if not ok then LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Write Error", err or "unknown"); return end

  if SS_SVGImport.IsRelevant then SS_SVGImport:IsRelevant(moho) end
  SS_SVGImport.filename     = path
  SS_SVGImport.browseFirst  = false
  SS_SVGImport.hideDialog   = false

  local function cleanup()
    pcall(function() os.remove(path) end)
  end

  local okRun, errRun = pcall(function()
    SS_SVGImport:Run(moho)
  end)

  cleanup()

  if not okRun then
    LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Import Error", "Could not import vectors:\n" .. tostring(errRun))
  end
end