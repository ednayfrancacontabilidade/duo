/* duo · guia de design */
(function () {
  "use strict";

  var reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  /* ---------- tema claro/escuro ---------- */
  var themeToggle = document.getElementById("theme-toggle");
  if (themeToggle) {
    var syncTheme = function () {
      var dark = document.documentElement.getAttribute("data-theme") === "dark";
      themeToggle.textContent = dark ? "☀" : "☾";
      themeToggle.setAttribute("aria-pressed", String(dark));
    };
    themeToggle.addEventListener("click", function () {
      var dark = document.documentElement.getAttribute("data-theme") === "dark";
      document.documentElement.setAttribute("data-theme", dark ? "light" : "dark");
      try { localStorage.setItem("duo-theme", dark ? "light" : "dark"); } catch (err) { /* modo privado */ }
      syncTheme();
    });
    syncTheme();
  }

  /* ---------- menu mobile ---------- */
  var header = document.querySelector(".site-header");
  var navToggle = document.getElementById("nav-toggle");
  var nav = document.getElementById("site-nav");

  if (navToggle && header && nav) {
    navToggle.addEventListener("click", function () {
      var open = header.classList.toggle("nav-open");
      navToggle.setAttribute("aria-expanded", String(open));
      var label = open ? "menuClose" : "menuOpen";
      navToggle.setAttribute("aria-label", window.DuoI18n ? DuoI18n.t(label) : (open ? "Fechar menu" : "Abrir menu"));
    });
    nav.addEventListener("click", function (event) {
      if (event.target.closest("a")) {
        header.classList.remove("nav-open");
        navToggle.setAttribute("aria-expanded", "false");
      }
    });
  }

  /* ---------- link ativo conforme a rolagem ---------- */
  var sections = Array.prototype.slice.call(document.querySelectorAll("main section[id]"));
  var navLinks = Array.prototype.slice.call(document.querySelectorAll(".site-nav a"));

  if ("IntersectionObserver" in window && sections.length && navLinks.length) {
    var spy = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (entry) {
          if (!entry.isIntersecting) return;
          var id = entry.target.id;
          navLinks.forEach(function (link) {
            link.classList.toggle("is-active", link.getAttribute("href") === "#" + id);
          });
        });
      },
      { rootMargin: "-40% 0px -55% 0px" }
    );
    sections.forEach(function (section) { spy.observe(section); });
  }

  /* ---------- copiar cores ---------- */
  var toast = document.getElementById("toast");
  var toastTimer = null;

  function showToast(message) {
    if (!toast) return;
    toast.textContent = message;
    toast.classList.add("is-visible");
    window.clearTimeout(toastTimer);
    toastTimer = window.setTimeout(function () {
      toast.classList.remove("is-visible");
    }, 1800);
  }

  document.querySelectorAll(".swatch").forEach(function (swatch) {
    swatch.addEventListener("click", function () {
      var hex = swatch.getAttribute("data-hex");
      var done = function () { showToast(hex + (window.DuoI18n ? DuoI18n.t("copied") : " copiado!")); };
      if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(hex).then(done, function () { showToast(hex); });
      } else {
        var field = document.createElement("textarea");
        field.value = hex;
        field.setAttribute("readonly", "");
        field.style.position = "fixed";
        field.style.opacity = "0";
        document.body.appendChild(field);
        field.select();
        try { document.execCommand("copy"); done(); } catch (err) { showToast(hex); }
        document.body.removeChild(field);
      }
    });
  });

  /* ---------- testador de tipografia ---------- */
  var slider = document.getElementById("type-slider");
  var preview = document.getElementById("type-preview");
  var readout = document.getElementById("type-readout");
  var textInput = document.getElementById("type-text");
  var presets = document.getElementById("type-presets");

  if (slider && preview && readout) {
    var syncPresets = function (size) {
      if (!presets) return;
      presets.querySelectorAll("button[data-size]").forEach(function (button) {
        button.classList.toggle("is-active", Number(button.getAttribute("data-size")) === size);
      });
    };

    var applySize = function (value) {
      var size = Math.min(160, Math.max(12, Number(value)));
      slider.value = size;
      preview.style.fontSize = size + "px";
      readout.textContent = size + " px";
      syncPresets(size);
    };

    slider.addEventListener("input", function () { applySize(slider.value); });

    if (presets) {
      presets.addEventListener("click", function (event) {
        var button = event.target.closest("button[data-size]");
        if (button) applySize(button.getAttribute("data-size"));
      });
    }

    if (textInput) {
      textInput.addEventListener("input", function () {
        preview.textContent = textInput.value.trim() ? textInput.value : "duo";
      });
    }

    applySize(slider.value);
  }

  /* ---------- galeria de pranchas ---------- */
  var TOTAL_PRINTS = 58;
  var prints = [];
  for (var i = 1; i <= TOTAL_PRINTS; i += 1) {
    prints.push(String(i).padStart(3, "0") + ".png");
  }

  var grid = document.getElementById("prints-grid");
  if (grid) {
    prints.forEach(function (file, index) {
      var button = document.createElement("button");
      button.type = "button";
      button.className = "print-btn";
      button.setAttribute("data-index", String(index));
      button.setAttribute("data-print", file.replace(".png", ""));
      button.setAttribute("aria-label", window.DuoI18n ? DuoI18n.t("openBoard", { n: file.replace(".png", "") }) : "Ampliar prancha " + file.replace(".png", ""));

      var img = document.createElement("img");
      img.src = "assets/prints/" + file;
      img.alt = window.DuoI18n ? DuoI18n.t("boardAlt", { n: file.replace(".png", "") }) : "Prancha " + file.replace(".png", "") + " do guia de design original";
      img.loading = "lazy";
      img.decoding = "async";
      img.width = 400;
      img.height = 300;

      button.appendChild(img);
      grid.appendChild(button);
    });
  }

  /* ---------- lightbox (galeria + pranchas citadas nas seções) ---------- */
  var dialog = document.getElementById("lightbox");
  var dialogImg = document.getElementById("lightbox-img");
  var counter = document.getElementById("lightbox-count");
  var prevBtn = document.getElementById("lightbox-prev");
  var nextBtn = document.getElementById("lightbox-next");
  var closeBtn = document.getElementById("lightbox-close");
  var current = 0;

  function showPrint(index) {
    current = (index + prints.length) % prints.length;
    var file = prints[current];
    dialogImg.src = "assets/prints/" + file;
    var number = file.replace(".png", "");
    dialogImg.alt = window.DuoI18n ? DuoI18n.t("boardAltBig", { n: number }) : "Prancha " + number + " do guia de design original, ampliada";
    var board = window.DuoI18n ? DuoI18n.t("board") : "prancha";
    var of = window.DuoI18n ? DuoI18n.t("of") : "de";
    counter.textContent = board + " " + number + " · " + (current + 1) + " " + of + " " + prints.length;
  }

  function openPrint(index) {
    if (!dialog || typeof dialog.showModal !== "function") return;
    showPrint(index);
    dialog.showModal();
  }

  document.addEventListener("click", function (event) {
    var trigger = event.target.closest("[data-print]");
    if (!trigger) return;
    openPrint(Number(trigger.getAttribute("data-print")) - 1);
  });

  if (dialog) {
    prevBtn.addEventListener("click", function () { showPrint(current - 1); });
    nextBtn.addEventListener("click", function () { showPrint(current + 1); });
    closeBtn.addEventListener("click", function () { dialog.close(); });
    dialog.addEventListener("click", function (event) {
      if (event.target === dialog) dialog.close();
    });
    dialog.addEventListener("keydown", function (event) {
      if (event.key === "ArrowLeft") { event.preventDefault(); showPrint(current - 1); }
      if (event.key === "ArrowRight") { event.preventDefault(); showPrint(current + 1); }
    });
  }

  /* ---------- animação de entrada ---------- */
  if (!reduceMotion && "IntersectionObserver" in window) {
    var revealTargets = document.querySelectorAll(
      ".section-head, .mission, .principle, .trait-list li, .voice, .duo-is-col, .notif, .split, .swatch, .type-specimen, .type-example, .type-rules, .type-play, .dd, .expression, .face-card, .cast-card, .bg-demo, .example, .section-divider, .anatomy-figure, .rule-card"
    );
    var revealer = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (entry) {
          if (entry.isIntersecting) {
            entry.target.classList.add("is-visible");
            revealer.unobserve(entry.target);
          }
        });
      },
      { threshold: 0.12 }
    );
    revealTargets.forEach(function (target, index) {
      target.classList.add("reveal");
      target.style.transitionDelay = (index % 6) * 40 + "ms";
      revealer.observe(target);
    });
  }
})();
