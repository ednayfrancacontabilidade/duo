/* Elminho Contaí · guia de marca */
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
      try { localStorage.setItem("elminho-theme", dark ? "light" : "dark"); } catch (err) { /* modo privado */ }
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
      navToggle.setAttribute("aria-label", open ? "Fechar menu" : "Abrir menu");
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
      var done = function () { showToast(hex + " copiado!"); };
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

  if (slider && preview && readout) {
    var applySize = function (value) {
      var size = Math.min(160, Math.max(12, Number(value)));
      slider.value = size;
      preview.style.fontSize = size + "px";
      readout.textContent = size + " px";
    };
    slider.addEventListener("input", function () { applySize(slider.value); });
    if (textInput) {
      textInput.addEventListener("input", function () {
        preview.textContent = textInput.value.trim() ? textInput.value : "Elminho Contaí";
      });
    }
    applySize(slider.value);
  }

  /* ---------- animação de entrada ---------- */
  if (!reduceMotion && "IntersectionObserver" in window) {
    var revealTargets = document.querySelectorAll(
      ".section-head, .mission, .principle, .trait-list li, .voice, .mascote-e-col, .notif, .split, .swatch, .type-specimen, .type-rules, .type-play, .dd, .section-divider, .rule-card"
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
