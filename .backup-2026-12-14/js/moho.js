/* duo · hub de scripting do Moho Pro */
(function () {
  "use strict";

  var data = window.MOHO_DATA;
  if (!data) return;

  var byId = function (id) { return document.getElementById(id); };

  function linkList(container, items) {
    if (!container) return;
    items.forEach(function (item) {
      var li = document.createElement("li");
      var a = document.createElement("a");
      a.href = item.path;
      a.textContent = item.name;
      li.appendChild(a);
      container.appendChild(li);
    });
  }

  /* ---------- classes ---------- */
  var classesGrid = byId("classes-grid");
  if (classesGrid) {
    data.classes.forEach(function (item) {
      var a = document.createElement("a");
      a.className = "class-item";
      a.href = item.path;
      a.textContent = item.name;
      classesGrid.appendChild(a);
    });
    byId("classes-count").textContent = "(" + data.classes.length + ")";
  }

  /* ---------- métodos agrupados por classe ---------- */
  var methodsList = byId("methods-list");
  var groups = [];
  if (methodsList) {
    var byClass = {};
    data.methods.forEach(function (method) {
      (byClass[method.cls] = byClass[method.cls] || []).push(method);
    });

    Object.keys(byClass)
      .sort(function (a, b) { return a.toLowerCase().localeCompare(b.toLowerCase()); })
      .forEach(function (cls) {
        var details = document.createElement("details");
        details.className = "method-group";

        var summary = document.createElement("summary");
        var name = document.createElement("span");
        name.className = "method-class";
        name.textContent = cls;
        var total = document.createElement("span");
        total.className = "method-total";
        total.textContent = byClass[cls].length;
        summary.appendChild(name);
        summary.appendChild(total);
        details.appendChild(summary);

        var ul = document.createElement("ul");
        byClass[cls].forEach(function (method) {
          var li = document.createElement("li");
          var a = document.createElement("a");
          a.href = method.path;
          a.textContent = method.name;
          li.appendChild(a);
          ul.appendChild(li);
        });
        details.appendChild(ul);
        methodsList.appendChild(details);
        groups.push(details);
      });

    byId("methods-count").textContent = "(" + data.methods.length + " " + (window.DuoI18n ? DuoI18n.t("inWord") : "em") + " " + groups.length + " classes)";
    document.addEventListener("duo:lang", function () {
      byId("methods-count").textContent = "(" + data.methods.length + " " + (window.DuoI18n ? DuoI18n.t("inWord") : "em") + " " + groups.length + " classes)";
    });
  }

  /* ---------- listas laterais ---------- */
  linkList(byId("snippets-list"), data.snippets);
  linkList(byId("modules-list"), data.modules);
  linkList(byId("tags-list"), data.tags);
  linkList(
    byId("versions-list"),
    data.versions.slice().sort(function (a, b) { return parseFloat(b.name) - parseFloat(a.name); })
  );

  /* ---------- busca ---------- */
  var search = byId("moho-search");
  var count = byId("moho-search-count");

  if (search && count) {
    var normalize = function (value) {
      return value.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
    };

    var apply = function () {
      var query = normalize(search.value.trim());
      var results = 0;

      var classItems = classesGrid ? classesGrid.querySelectorAll(".class-item") : [];
      classItems.forEach(function (item) {
        var hit = !query || normalize(item.textContent).indexOf(query) !== -1;
        item.hidden = !hit;
        if (hit && query) results += 1;
      });

      groups.forEach(function (group) {
        var groupHits = 0;
        group.querySelectorAll("li").forEach(function (li) {
          var hit = !query || normalize(li.textContent).indexOf(query) !== -1;
          li.hidden = !hit;
          if (hit) groupHits += 1;
        });
        group.hidden = groupHits === 0;
        group.open = Boolean(query) && groupHits > 0;
        if (query) results += groupHits;
      });

      document.querySelectorAll("#snippets-list li").forEach(function (li) {
        var hit = !query || normalize(li.textContent).indexOf(query) !== -1;
        li.hidden = !hit;
        if (hit && query) results += 1;
      });

      if (query) {
        count.textContent = results === 1
          ? (window.DuoI18n ? DuoI18n.t("result", { n: results }) : results + " resultado")
          : (window.DuoI18n ? DuoI18n.t("results", { n: results }) : results + " resultados");
      } else {
        count.textContent = data.counts.classes + " classes · " + data.counts.methods + " " + (window.DuoI18n ? DuoI18n.t("methods") : "métodos");
      }
    };

    search.addEventListener("input", apply);
    document.addEventListener("duo:lang", apply);
    apply();
  }
})();
