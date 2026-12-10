/*
 * duo_constructor.js
 * Torna o Script Constructor do espelho totalmente funcional offline:
 * intercepta os botões de preview/download e gera o Lua localmente
 * (o original dependia do endpoint script_constructor/generate no servidor).
 */
$(function () {
  "use strict";

  function ul2js($ul) {
    var result = [];
    $ul.children(".sz-container").each(function () {
      result.push(li2js($(this)));
    });
    return result;
  }

  function li2js($li) {
    var data = $li.data();
    if (data.type === "block") {
      data.elements = ul2js($li.children("ul").first());
    } else if (data.type === "PopupDialog") {
      var $dialog = $li.find(".popup-dialog").first();
      data.dialog = $dialog.data();
      data.dialog.name = data.dialogName;
      data.dialog.elements = ul2js($dialog.children("ul").first());
    }
    return data;
  }

  function createObject() {
    var obj = {};
    obj.type = $('input[name="type"]:checked').val();
    $(".setting").each(function () {
      var $this = $(this);
      if ($this.attr("type") === "checkbox") {
        obj[$this.attr("name")] = $this.prop("checked");
      } else {
        obj[$this.attr("name")] = $this.val();
      }
    });
    var $toolPanel = $("#toolPanel");
    if ($toolPanel.is(":visible")) obj.toolPanel = ul2js($toolPanel.children("ul").first());
    var $buttonDialogPanel = $("#buttonDialogPanel");
    if ($buttonDialogPanel.is(":visible")) {
      var dialog = {};
      dialog.name = $("#script_name").val() + "Dialog";
      dialog.ui_label = $("#ui_label").val();
      dialog.elements = ul2js($buttonDialogPanel.children("ul").first());
      obj.buttonDialog = dialog;
    }
    return obj;
  }

  function download(lua, filename) {
    var blob = new Blob([lua], { type: "text/plain;charset=utf-8" });
    var link = document.createElement("a");
    link.href = window.URL.createObjectURL(blob);
    link.download = (filename || "script") + ".lua";
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  }

  function preview(lua) {
    var $shroud = $("<div>").addClass("shroud").appendTo("body");
    var $preview = $("<div>").addClass("preview").appendTo("body");
    var $code = $("<div>").addClass("code lua hljs").css({
      "background": "#fafafa",
      "border-radius": "10px",
      "box-shadow": "0 12px 40px rgba(0,0,0,.35)"
    }).appendTo($preview);
    var $pre = $("<pre>").css({
      "white-space": "pre-wrap",
      "word-break": "break-word",
      "font-size": "13px",
      "line-height": "1.5",
      "max-height": "78vh",
      "overflow": "auto",
      "margin": "0"
    }).text(lua).appendTo($code);
    if (window.hljs) {
      try { window.hljs.highlightElement($pre[0]); } catch (err) { /* segue o jogo */ }
    }
    $preview.fadeIn(300);
    $shroud.on("click", function () {
      $preview.remove();
      $shroud.remove();
    });
  }

  /* captura o clique antes dos handlers originais (que dependem do servidor) */
  document.addEventListener("click", function (event) {
    var target = event.target.closest("#download, #preview");
    if (!target) return;
    event.preventDefault();
    event.stopPropagation();
    if (!window.DuoScriptGenerator) return;
    var lua = window.DuoScriptGenerator.generate(createObject());
    if (target.id === "download") {
      download(lua, document.getElementById("filename").value);
    } else {
      preview(lua);
    }
  }, true);
});
