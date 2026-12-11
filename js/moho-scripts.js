/* duo · catálogo dos scripts da comunidade do Moho */
(function () {
  "use strict";

  var data = window.MOHO_SCRIPTS;
  if (!data) return;

  var grid = document.getElementById("script-grid");
  var search = document.getElementById("script-search");
  var count = document.getElementById("script-search-count");
  var chips = document.getElementById("prefix-chips");
  var empty = document.getElementById("script-empty");
  if (!grid) return;

  var GITHUB = "https://github.com/ednayfrancacontabilidade/duo/tree/main/";
  var COLORS = ["#58CC02", "#1CB0F6", "#CE82FF", "#FFC800", "#FF4B4B", "#FF9600", "#2B70C9", "#89E219"];
  var activePrefix = "todos";
  var cards = [];

  function t(key, vars) {
    return window.DuoI18n ? DuoI18n.t(key, vars) : key;
  }

  function normalize(value) {
    return String(value || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
  }

  function colorFor(prefix) {
    var hash = 0;
    for (var i = 0; i < prefix.length; i += 1) hash = (hash * 31 + prefix.charCodeAt(i)) % 997;
    return COLORS[hash % COLORS.length];
  }

  function link(href, text, external) {
    var a = document.createElement("a");
    a.href = href;
    a.textContent = text;
    if (external) {
      a.target = "_blank";
      a.rel = "noopener";
    }
    return a;
  }

  function buildCard(item) {
    var card = document.createElement("article");
    card.className = "script-card";

    var head = document.createElement("header");
    var title = document.createElement("h3");
    title.textContent = item.title;
    var badge = document.createElement("span");
    badge.className = "prefix-badge";
    badge.textContent = item.prefix;
    badge.style.setProperty("--badge", colorFor(item.prefix));
    head.appendChild(title);
    head.appendChild(badge);

    var caption = document.createElement("p");
    caption.className = "script-caption";
    caption.textContent = item.scriptName || item.caption || "layer script";

    var note = document.createElement("p");
    note.className = "script-note";
    note.textContent = item.note || "";

    var meta = document.createElement("ul");
    meta.className = "script-meta";
    [
      [item.lua, "lua"],
      [item.files, t("filesWord")],
      [item.kb, "KB"]
    ].forEach(function (pair) {
      var li = document.createElement("li");
      var strong = document.createElement("strong");
      strong.textContent = pair[0];
      li.appendChild(strong);
      li.appendChild(document.createTextNode(" " + pair[1]));
      meta.appendChild(li);
    });

    var links = document.createElement("div");
    links.className = "script-links";
    links.appendChild(link(GITHUB + item.path, t("codeOnGithub"), true));
    if (item.mainLua) links.appendChild(link(item.mainLua, t("openLua")));

    card.appendChild(head);
    card.appendChild(caption);
    if (item.note) card.appendChild(note);
    card.appendChild(meta);
    card.appendChild(links);

    card.dataset.search = normalize([item.folder, item.scriptName, item.caption, item.note, item.prefix].join(" "));
    card.dataset.prefix = item.prefix;
    return card;
  }

  function updateCount(shown) {
    if (!count) return;
    if (!search || !search.value.trim()) {
      count.textContent = data.count + " scripts";
    } else {
      count.textContent = t(shown === 1 ? "result" : "results", { n: shown });
    }
  }

  function apply() {
    var query = search ? normalize(search.value.trim()) : "";
    var shown = 0;
    cards.forEach(function (card) {
      var hitPrefix = activePrefix === "todos" || card.dataset.prefix === activePrefix;
      var hitQuery = !query || card.dataset.search.indexOf(query) !== -1;
      var visible = hitPrefix && hitQuery;
      card.hidden = !visible;
      if (visible) shown += 1;
    });
    if (empty) empty.hidden = shown !== 0;
    updateCount(shown);
  }

  function renderChips() {
    if (!chips) return;
    var entries = Object.keys(data.prefixes)
      .map(function (prefix) { return [prefix, data.prefixes[prefix]]; })
      .sort(function (a, b) { return b[1] - a[1] || a[0].localeCompare(b[0]); });
    entries.unshift(["todos", data.count]);
    entries.forEach(function (entry) {
      var button = document.createElement("button");
      button.type = "button";
      button.className = "prefix-chip";
      button.dataset.prefix = entry[0];
      button.appendChild(document.createTextNode(entry[0] === "todos" ? t("allWord") : entry[0]));
      var small = document.createElement("span");
      small.textContent = entry[1];
      button.appendChild(small);
      button.addEventListener("click", function () {
        activePrefix = entry[0];
        chips.querySelectorAll(".prefix-chip").forEach(function (chip) {
          chip.classList.toggle("is-active", chip === button);
        });
        apply();
      });
      chips.appendChild(button);
    });
    chips.querySelector(".prefix-chip").classList.add("is-active");
  }

  data.scripts.forEach(function (item) {
    var card = buildCard(item);
    cards.push(card);
    grid.appendChild(card);
  });

  renderChips();
  if (search) search.addEventListener("input", apply);
  document.addEventListener("duo:lang", function () {
    apply();
    if (chips) {
      var all = chips.querySelector('.prefix-chip[data-prefix="todos"]');
      if (all) all.childNodes[0].nodeValue = t("allWord");
    }
    cards.forEach(function (card) {
      var links = card.querySelectorAll(".script-links a");
      if (links[0]) links[0].textContent = t("codeOnGithub");
      if (links[1]) links[1].textContent = t("openLua");
    });
  });
  apply();
})();
