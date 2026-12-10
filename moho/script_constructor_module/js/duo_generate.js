/*
 * duo_generate.js
 * Gerador local (offline) equivalente ao endpoint script_constructor/generate
 * do mohoscripting.com. Recebe o mesmo JSON que a página new_script.html
 * monta e devolve o código Lua do script do Moho.
 */
(function () {
  "use strict";

  var T = "\t";
  var BANNER = "-- **************************************************";

  function quote(value) {
    return "'" + String(value == null ? "" : value).replace(/\\/g, "\\\\").replace(/'/g, "\\'") + "'";
  }

  function truthy(value) {
    return value === true || value === "true" || value === 1 || value === "1";
  }

  function asBool(value) {
    return truthy(value) ? "true" : "false";
  }

  function asNumber(value, fallback) {
    var n = Number(value);
    return isNaN(n) ? (fallback || 0) : n;
  }

  function walk(elements, fn) {
    (elements || []).forEach(function (el) {
      fn(el);
      if (el.type === "block") walk(el.elements, fn);
      if (el.type === "PopupDialog" && el.dialog) walk(el.dialog.elements, fn);
    });
  }

  /* nome da constante de mensagem: usa o campo `message` quando é identificador */
  function messageName(el, index) {
    var msg = String(el.message == null ? "" : el.message);
    if (/^[A-Za-z_][A-Za-z0-9_]*$/.test(msg) && msg !== "0") return msg;
    return (el.type === "ImageButton" ? "IMG_BUTTON_" : "BUTTON_") + index;
  }

  function messagingElements(elements) {
    var list = [];
    walk(elements, function (el) {
      if (el.type === "Button" || el.type === "ImageButton") list.push(el);
    });
    return list;
  }

  function dialogWidgets(elements, indent) {
    var out = [];
    var pad = indent || T;
    (elements || []).forEach(function (el) {
      var start = out.length;
      switch (el.type) {
        case "CheckBox":
          out.push(pad + "d." + el.name + " = LM.GUI.CheckBox(" + quote(el.label) + ", " + (el.message || 0) + ")");
          out.push(pad + "l:AddChild(d." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "RadioButton":
          out.push(pad + "d." + el.name + " = LM.GUI.RadioButton(" + quote(el.label) + ", " + (el.message || 0) + ")");
          out.push(pad + "l:AddChild(d." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "DynamicText":
          out.push(pad + "d." + el.name + " = LM.GUI.DynamicText(" + quote(el.label) + ", " + (el.message || 0) + ")");
          out.push(pad + "l:AddChild(d." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "TextControl":
          out.push(pad + "d." + el.name + " = LM.GUI.TextControl(" + asNumber(el.value) + ", " + quote(el.initialText) + ", " + (el.message || 0) + ", " + (el.textType || "LM.GUI.FIELD_FLOAT") + ", " + quote(el.label) + ")");
          out.push(pad + "l:AddChild(d." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "Button":
          out.push(pad + "d." + el.name + " = LM.GUI.Button(" + quote(el.label) + ", d." + messageName(el) + ")");
          out.push(pad + "l:AddChild(d." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "ImageButton":
          out.push(pad + "d." + el.name + " = LM.GUI.ImageButton(" + quote(el.path) + ", '', " + asBool(el.actAsCheckbox) + ", d." + messageName(el) + ", " + asBool(el.recolor) + ")");
          out.push(pad + "l:AddChild(d." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "Menu":
          out.push(pad + "d." + el.name + " = LM.GUI.Menu(" + quote(el.label) + ")");
          out.push(pad + "d." + el.name + "_popup = LM.GUI.PopupMenu(" + asNumber(el.width, 120) + ", true)");
          out.push(pad + "d." + el.name + "_popup:SetMenu(d." + el.name + ")");
          out.push(pad + "d." + el.name + ":AddItem(" + quote(el.label) + ", 0, 0)");
          out.push(pad + "l:AddChild(d." + el.name + "_popup, " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "Divider":
          out.push(pad + "l:AddChild(LM.GUI.Divider(" + asBool(el.vertical) + "), " + el.alignment + ")");
          break;
        case "Padding":
          out.push(pad + "l:AddPadding(" + asNumber(el.padding) + ")");
          break;
        case "PopupDialog":
          out.push(pad + "self." + el.name + " = LM.GUI.PopupDialog(" + quote(el.label) + ", " + asBool(el.lockOpen) + ", " + (el.message || 0) + ")");
          out.push(pad + "self." + el.name + ":SetDialog(d." + (el.dialogName || (el.dialog && el.dialog.name) || el.name) + ":new())");
          out.push(pad + "l:AddChild(self." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "block":
          out = out.concat(dialogWidgets(el.elements, pad));
          break;
        default:
          break;
      }
      if (out.length > start && start > 0) out.splice(start, 0, "");
    });
    return out;
  }

  function toolWidgets(elements, indent) {
    var out = [];
    var pad = indent || T;
    (elements || []).forEach(function (el) {
      var start = out.length;
      switch (el.type) {
        case "CheckBox":
          out.push(pad + "self." + el.name + " = LM.GUI.CheckBox(" + quote(el.label) + ", " + (el.message || 0) + ")");
          out.push(pad + "layout:AddChild(self." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "RadioButton":
          out.push(pad + "self." + el.name + " = LM.GUI.RadioButton(" + quote(el.label) + ", " + (el.message || 0) + ")");
          out.push(pad + "layout:AddChild(self." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "DynamicText":
          out.push(pad + "self." + el.name + " = LM.GUI.DynamicText(" + quote(el.label) + ", " + (el.message || 0) + ")");
          out.push(pad + "layout:AddChild(self." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "TextControl":
          out.push(pad + "self." + el.name + " = LM.GUI.TextControl(" + asNumber(el.value) + ", " + quote(el.initialText) + ", " + (el.message || 0) + ", " + (el.textType || "LM.GUI.FIELD_FLOAT") + ", " + quote(el.label) + ")");
          out.push(pad + "layout:AddChild(self." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "Button":
          out.push(pad + "self." + el.name + " = LM.GUI.Button(" + quote(el.label) + ", self." + messageName(el) + ")");
          out.push(pad + "layout:AddChild(self." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "ImageButton":
          out.push(pad + "self." + el.name + " = LM.GUI.ImageButton(" + quote(el.path) + ", '', " + asBool(el.actAsCheckbox) + ", self." + messageName(el) + ", " + asBool(el.recolor) + ")");
          out.push(pad + "layout:AddChild(self." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "Menu":
          out.push(pad + "self." + el.name + " = LM.GUI.Menu(" + quote(el.label) + ")");
          out.push(pad + "self." + el.name + "_popup = LM.GUI.PopupMenu(" + asNumber(el.width, 120) + ", true)");
          out.push(pad + "self." + el.name + "_popup:SetMenu(self." + el.name + ")");
          out.push(pad + "self." + el.name + ":AddItem(" + quote(el.label) + ", 0, 0)");
          out.push(pad + "layout:AddChild(self." + el.name + "_popup, " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "Divider":
          out.push(pad + "layout:AddChild(LM.GUI.Divider(" + asBool(el.vertical) + "), " + el.alignment + ")");
          break;
        case "Padding":
          out.push(pad + "layout:AddPadding(" + asNumber(el.padding) + ")");
          break;
        case "PopupDialog":
          out.push(pad + "self.dlog = " + (el.dialogName || (el.dialog && el.dialog.name) || el.name) + ":new()");
          out.push(pad + "self." + el.name + " = LM.GUI.PopupDialog(" + quote(el.label) + ", " + asBool(el.lockOpen) + ", " + (el.message || 0) + ")");
          out.push(pad + "self." + el.name + ":SetDialog(self.dlog)");
          out.push(pad + "layout:AddChild(self." + el.name + ", " + el.alignment + ", " + asNumber(el.padding) + ")");
          break;
        case "block":
          out = out.concat(toolWidgets(el.elements, pad));
          break;
        default:
          break;
      }
      if (out.length > start && start > 0) out.splice(start, 0, "");
    });
    return out;
  }

  function dialogBlock(dialog) {
    var out = [];
    var name = dialog.name || "Dialog";
    var elements = dialog.elements || [];
    var messagers = messagingElements(elements);

    out.push(BANNER);
    out.push("-- " + name);
    out.push(BANNER);
    out.push("");
    out.push("local " + name + " = {}");
    out.push("");
    messagers.forEach(function (el, i) {
      out.push(name + "." + messageName(el, i + 1) + " = MOHO.MSG_BASE" + (i ? " + " + i : ""));
    });
    if (messagers.length) out.push("");
    out.push("function " + name + ":new()");
    out.push(T + "local d = LM.GUI.SimpleDialog(" + quote(dialog.ui_label || "") + ", " + name + ")");
    out.push(T + "local l = d:GetLayout()");
    out.push("");
    dialogWidgets(elements).forEach(function (line) { out.push(line); });
    out.push(T + "return d");
    out.push("end");
    out.push("");
    if (messagers.length) {
      out.push("function " + name + ":HandleMessage(msg)");
      messagers.forEach(function (el, i) {
        out.push(T + (i ? "elseif" : "if") + " msg == self." + messageName(el, i + 1) + " then");
        out.push(T + T + "print('Message " + messageName(el, i + 1) + " received')");
      });
      out.push(T + "else");
      out.push(T + T);
      out.push(T + "end");
      out.push("end");
      out.push("");
      out.push("");
    }
    return out;
  }

  function generate(o) {
    o = o || {};
    var name = o.script_name || "ScriptName";
    var uiLabel = o.ui_label || "";
    var creator = o.creator || "";
    var description = o.description || "";
    var loc = truthy(o.EnableLocalization);
    var out = [];

    function banner(text) {
      out.push(BANNER);
      out.push("-- " + text);
      out.push(BANNER);
    }

    /* ---------- cabeçalho ---------- */
    banner("Provide Moho with the name of this script object");
    out.push("");
    out.push('ScriptName = "' + name + '"');
    out.push("");
    banner("General information about this script");
    out.push("");
    out.push(name + " = {}");
    out.push("");
    out.push("function " + name + ":Name()");
    out.push(T + "return " + (loc ? "self:Localize('UILabel')" : quote(uiLabel)));
    out.push("end");
    out.push("");
    out.push("function " + name + ":Version()");
    out.push(T + "return '1.0'");
    out.push("end");
    out.push("");
    out.push("function " + name + ":UILabel()");
    out.push(T + "return " + (loc ? "self:Localize('UILabel')" : quote(uiLabel)));
    out.push("end");
    out.push("");
    out.push("function " + name + ":Creator()");
    out.push(T + "return " + quote(creator));
    out.push("end");
    out.push("");
    out.push("function " + name + ":Description()");
    out.push(T + "return " + (loc ? "self:Localize('Description')" : quote(description)));
    out.push("end");
    out.push("");
    if (truthy(o.ColorizeIcon)) {
      out.push("function " + name + ":ColorizeIcon()");
      out.push(T + "return true");
      out.push("end");
      out.push("");
    }

    /* ---------- relevância ---------- */
    banner("Is Relevant / Is Enabled");
    out.push("");
    out.push("function " + name + ":IsRelevant(moho)");
    out.push(T + "return true");
    out.push("end");
    out.push("");
    out.push("function " + name + ":IsEnabled(moho)");
    out.push(T + "return true");
    out.push("end");
    out.push("");

    /* ---------- valores recorrentes ---------- */
    var panelElements = o.toolPanel || [];
    var recurring = [];
    walk(panelElements, function (el) {
      if (el.type === "ImageButton" && truthy(el.actAsCheckbox)) {
        recurring.push({ variable: el.variable || "imgBoolean", value: el.value });
      }
    });
    if (recurring.length) {
      banner("Recurring Values");
      out.push("");
      recurring.forEach(function (item) {
        out.push(name + "." + item.variable + " = " + asBool(item.value));
      });
      out.push("");
      banner("Prefs");
      out.push("");
      out.push("function " + name + ":LoadPrefs(prefs)");
      recurring.forEach(function (item) {
        out.push(T + "self." + item.variable + " = prefs:GetBool(\"" + name + "." + item.variable + "\", " + asBool(item.value) + ")");
      });
      out.push("end");
      out.push("");
      out.push("function " + name + ":SavePrefs(prefs)");
      recurring.forEach(function (item) {
        out.push(T + "prefs:SetBool(\"" + name + "." + item.variable + "\", self." + item.variable + ")");
      });
      out.push("end");
      out.push("");
      out.push("function " + name + ":ResetPrefs()");
      recurring.forEach(function (item) {
        out.push(T + "self." + item.variable + " = " + asBool(item.value));
      });
      out.push("end");
      out.push("");
    }

    /* ---------- teclado / mouse ---------- */
    var handlers = [];
    if (truthy(o.NonDragMouseMove)) {
      handlers.push(["NonDragMouseMove()", [T + "return true"]]);
    }
    if (truthy(o.OnMouseDown)) handlers.push(["OnMouseDown(moho, mouseEvent)", [T]]);
    if (truthy(o.OnMouseMoved)) handlers.push(["OnMouseMoved(moho, mouseEvent)", [T]]);
    if (truthy(o.OnMouseUp)) handlers.push(["OnMouseUp(moho, mouseEvent)", [T]]);
    if (truthy(o.OnKeyDown)) handlers.push(["OnKeyDown(moho, keyEvent)", [T]]);
    if (truthy(o.OnKeyUp)) handlers.push(["OnKeyUp(moho, keyEvent)", [T]]);
    if (truthy(o.OnInputDeviceEvent)) handlers.push(["OnInputDeviceEvent(moho, deviceEvent)", [T]]);
    if (truthy(o.DrawMe)) {
      handlers.push(["DrawMe(moho, view)", [
        T + "local mesh = moho:DrawingMesh()",
        T + "if (mesh == nil) then",
        T + T + "return",
        T + "end",
        "",
        T + "local g = view:Graphics()",
        T + "local matrix = LM.Matrix:new_local()",
        "",
        T + "moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)",
        T + "g:Push()",
        T + "g:ApplyMatrix(matrix)",
        "",
        ""
      ]]);
    }
    if (o.type === "tool" && handlers.length) {
      banner("Keyboard/Mouse Control");
      out.push("");
      handlers.forEach(function (handler) {
        out.push("function " + name + ":" + handler[0]);
        handler[1].forEach(function (line) { out.push(line); });
        out.push("end");
        out.push("");
      });
    }

    /* ---------- localização ---------- */
    if (loc) {
      banner("Localization");
      out.push("");
      out.push("function " + name + ":Localize(text)");
      out.push(T + "local phrase = {}");
      out.push("");
      out.push(T + "phrase['Description'] = " + quote(description));
      out.push(T + "phrase['UILabel'] = " + quote(uiLabel));
      out.push("");
      out.push("");
      out.push(T + 'local fileWord = MOHO.Localize("/Menus/File/File=File")');
      out.push(T + 'if fileWord == "Файл" then');
      out.push(T + T + "phrase['Description'] = " + quote(description));
      out.push(T + T + "phrase['UILabel'] = " + quote(uiLabel));
      out.push("");
      out.push(T + "end");
      out.push("");
      out.push(T + "return phrase[text]");
      out.push("end");
      out.push("");
    }

    /* ---------- diálogos de popup ---------- */
    walk(panelElements, function (el) {
      if (el.type === "PopupDialog") {
        var dialog = el.dialog || { name: el.dialogName || el.name, elements: [] };
        dialog.name = el.dialogName || dialog.name;
        dialogBlock(dialog).forEach(function (line) { out.push(line); });
      }
    });

    /* ---------- painel da ferramenta ---------- */
    if (o.type === "tool" && panelElements.length) {
      var toolMessagers = messagingElements(panelElements);
      banner("Tool Panel Layout");
      out.push("");
      toolMessagers.forEach(function (el, i) {
        out.push(name + "." + messageName(el, i + 1) + " = MOHO.MSG_BASE" + (i ? " + " + i : ""));
      });
      if (toolMessagers.length) out.push("");
      out.push("function " + name + ":DoLayout(moho, layout)");
      toolWidgets(panelElements).forEach(function (line) { out.push(line); });
      out.push("end");
      out.push("");
      var imageButtons = [];
      walk(panelElements, function (el) {
        if (el.type === "ImageButton" && truthy(el.actAsCheckbox)) imageButtons.push(el);
      });
      if (imageButtons.length) {
        out.push("function " + name + ":UpdateWidgets(moho)");
        imageButtons.forEach(function (el) {
          out.push(T + name + "." + el.name + ":SetValue(self." + (el.variable || "imgBoolean") + ")");
        });
        out.push("end");
        out.push("");
      }
      if (toolMessagers.length) {
        out.push("function " + name + ":HandleMessage(moho, view, msg)");
        toolMessagers.forEach(function (el, i) {
          out.push(T + (i ? "elseif" : "if") + " msg == self." + messageName(el, i + 1) + " then");
          out.push(T + T + "print('Message " + messageName(el, i + 1) + " received')");
        });
        out.push(T + "else");
        out.push(T + T);
        out.push(T + "end");
        out.push("end");
        out.push("");
      }
    }

    /* ---------- diálogo principal (tipo button) ---------- */
    if (o.type === "button" && o.buttonDialog) {
      dialogBlock(o.buttonDialog).forEach(function (line) { out.push(line); });
      banner("The guts of this script");
      out.push("");
      out.push("function " + name + ":Run(moho)");
      out.push(T + "local dlog = " + o.buttonDialog.name + ":new(moho)");
      out.push(T + "if (dlog:DoModal() == LM.GUI.MSG_CANCEL) then");
      out.push(T + T + "return");
      out.push(T + "end");
      out.push(T);
      out.push(T + "moho.document:SetDirty()");
      out.push(T + "moho.document:PrepUndo(nil)");
      out.push(T);
      out.push(T + "-- Your code here:");
      out.push(T);
      out.push("end");
      out.push("");
    }

    return out.join("\n");
  }

  window.DuoScriptGenerator = { generate: generate };
})();
