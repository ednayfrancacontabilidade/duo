function HS_formatUserData (...)

--
-- **	version 1.1 Sept 9 2021
--
--	calling protocol: string = HS_formatUserData (v1, v2, ...vn) 
--	where v is any expression or variable including moho userdata types or
--	{"string", v} where "string" is prefixed to the formatted v or
--	{"-string", v where "string" is suffixed to the formatted v
--
--	the data is interpreted as far as is possible which includes just recognising that the data item is (e.g.) an LM_Matrix
--	all the way through to (e.g.) formatting vectors as {x, y, z}
--
--	string is a "print ready" text string, with line breaks every 130-ish characters
--
--

	local function noOp(v)
		return v
	end

	local function justType(v)
		return type(v) 
	end

	local function doNil(v)
		return "nil" 
	end

	local function getName(v)
		local s = justType(v)
		if type(v.Name) == "function" then
			s = v.Name(v)
			if #s == 0 then
				s = "Unnamed moho object"
			else
				s = "Moho object named \"" .. s .. "\""
			end
		end
		return s 
	end

	local function doNum (v)
		local n = v
		local large = 100000
		if v < large then
			n = (math.floor ((v * large) + 0.5)) / large
			end
		return (string.format ("%.7g", n))
	end

	local function fmtUnknown (dt, var)

		local types = {
		{"nil", doNil},
		{"boolean", tostring},
		{"number", doNum},
		{"string", noOp},
		{"function", justType},
		{"userdata", getName},
		{"thread", justType},
		{"table", justType}
		}

		local i, s
		local t = type(var)
		local s = "Datatype Error"



		for i = 1, #types do
			if t == types[i][1] then
				s = types[i][2](var)
				break
			end
		end
		return s
	end

	local function fmtHSV (dt, var)
		local s = " {".. tostring(var.h) .. ", " .. tostring(var.s) .. ", " .. tostring(var.v) .. ", " .. tostring(var.a) .. "}"
		return dt .. s
	end

	local function fmtCV (dt, var)
		local s = " {".. doNum(var.r) .. ", " .. doNum(var.g) .. ", " .. doNum(var.b) .. ", " .. doNum(var.a) .. "}"
		return dt .. s
	end

	local function fmtMat (dt, var)
		return (dt)
	end

	local function fmtPt (dt, var)
		local s = " {".. tostring(var.x) .. ", " .. tostring(var.y) .. "}"
		return dt .. s
	end

	local function fmtRect (dt, var)
		local s = " {" .. "{" .. tostring(var.left) .. ", " .. tostring(var.top) .. "}; {".. tostring(var.right) .. ", " .. tostring(var.bottom) .. "}}"
		return dt .. s
	end

	local function fmtStrg (dt, var)
		return (var:Buffer())
	end

	local function fmtVec2 (dt, var)
		local s = " {" .. string.format ("%g", var.x) .. ", " .. string.format ("%g", var.y) .. "}"
		return dt .. s
	end

	local function fmtVec3 (dt, var)
		local s
		if dt == "" then
			s = "{"
		else
			s = " {"
		end 
		s = s .. string.format ("%g", var.x) .. ", " .. string.format ("%g", var.y) .. ", " .. string.format ("%g", var.z) .."}"
		return dt .. s
	end

	local function fmtBB (dt, var)
		local s = " {" .. fmtVec3 ("", var.fMin) .. "; " .. fmtVec3 ("", var.fMax) .. "}"
		return dt .. s
	end

	local noPfx = false -- put the data type prefix

	local function checkVar (var)
		local properties = {}
		local methods = {}

		local signatures = {

		{"Unknown", {},{}, fmtUnknown},
		{"LM.hsv_color", {"a", "h", "s", "v"}, {}, fmtHSV},
		{"LM.BBox", {"fMax", "fMin"}, {}, fmtBB},
		{"LM.ColorVector", {"a", "b", "g", "r"}, {}, fmtCV},
		{"LM.Matrix", {}, {"Identity"}, fmtMat},
		{"LM.Point", {"x", "y"}, {"-Norm"}, fmtPt},
		{"LM.Rect", {"bottom", "left", "right", "top"}, {}, fmtRect},
		{"LM.String", {}, {"Buffer"}, fmtStrg},
		{"LM.Vector2", {"x", "y"}, {"Norm"}, fmtVec2},
		{"LM.Vector3", {"x", "y", "z"}, {}, fmtVec3}
		}

		local sigType, sigProp, sigMeth, sigFmt = 1, 2, 3, 4 -- signature table entry indices

		local keymethod = {}
		local allKeys = false
		local possibles = {}
		local poss = false
		local chosen
		local d, i, j, k, m, n, p, q, r, s, t, v, w


		local mt = getmetatable(var)
		if mt then
			n = 0
			s = ""
			properties = {}
			methods = {}
			for i,v in pairs(mt) do
				if (type(v) == "table") then
					for k,d in pairs(v) do
						if i == ".get" then 
							table.insert (properties, k)
						end
					end
				elseif type(v) == "function" then
					n = n + 1
					if i:sub(1,2) == "__" or i:sub(1,1) == "." then
					else
						table.insert (methods, i)
					end
				end
			end

			keymethod = {}

			local search = ""
			local gotThisR
			local findKey
			for q = 1, #signatures do
				allKeys = #signatures[q][sigMeth] > 0 
				for r = 1, #signatures[q][sigMeth] do
					gotThisR = false
					if signatures[q][sigMeth][r]:sub(1,1) == "-" then
						findKey = false
						search = signatures[q][sigMeth][r]:sub(2)
					else
						findKey = true
						search = signatures[q][sigMeth][r]
					end

					for m = 1, #methods do
						if methods[m] == search then -- found this r
							gotThisR = true
							break
						end	
					end

					if not (gotThisR == findKey) then
						allKeys = false
						break
					end
				end
				if allKeys then
					table.insert (keymethod, q)
				end

			end

			table.sort (properties)
			possibles = {}

			for q = 1, #signatures do
				poss = true
				if #properties == #signatures[q][sigProp] then
					for r = 1, #properties do
						if properties[r] ~= signatures[q][sigProp][r] then
							poss = false
							break
						end
					end
				else
					poss = false
				end
				if poss then
					table.insert (possibles, q)
				end
			end

			chosen = 0 -- not found
			if #possibles == 1 then
				chosen = possibles[1]
			else
				for m = 1, #possibles do
					for r = 1, #methods do
						if possibles[m] == keymethod[r] then
							chosen = possibles[m]
							break
						end
					end
				end
			end
			if chosen > 0 then
			else
				chosen = 1
			end
		else
--			no metatable; might be our "tagged" variable

			chosen = 1

			if type(var) == "table" and #var == 2 and type(var[1]) == "string" then
				noPfx = true
				local t = checkVar (var[2])
				if var[1]:sub(1,1) == "-" then
					s = t .. " " .. var[1]:sub(-(#var[1]-1))
				else
					s = var[1] .. " " .. t
				end
				var = s
			end
		end
		if noPfx then
			s = signatures[chosen][sigFmt]("", var)
		else
			s = signatures[chosen][sigFmt](signatures[chosen][sigType], var)
		end
		return (s)
	end

	noPfx = false
	local len = 0
	local arg = {...}
	local s = ""
	local i, t, v
	for i = 1, #arg do --- can't use ipairs as a "nil" terminates the scan
		v = arg[i]
		if len > 132 then
			s = s .. "\n"
			len = 0
		end
		t = checkVar (v)
		s = s .. t .. ";  "
		len = len + 3 + #t
	end
	return (s:sub(1,#s-3))

end

