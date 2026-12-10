(function() {

  const TV_ID = "lostmarble_tv_mg_v1"; // internal tracking id
  const UNIQUE_TTL_HOURS = 24;

  function ga4send(eventName, params) {
    if (typeof gtag === "function") {
      gtag('event', eventName, params);
    }
  }

  function uniqueStorageKey() {
    return `tv_unique_${TV_ID}`;
  }

  function canSendUnique() {
    const last = localStorage.getItem(uniqueStorageKey());
    if (!last) return true;

    const elapsed = Date.now() - parseInt(last, 10);
    return elapsed > UNIQUE_TTL_HOURS * 60 * 60 * 1000;
  }

  function markUnique() {
    localStorage.setItem(uniqueStorageKey(), Date.now().toString());
  }

  function trackImpression() {
    // total impressions
    ga4send("moho_tv_impression", {
      tv_id: TV_ID,
      page_location: window.location.href
    });

    // unique impressions
    if (canSendUnique()) {
      ga4send("moho_tv_impression_unique", {
        tv_id: TV_ID,
        page_location: window.location.href
      });
      markUnique();
    }
  }

  function trackClick() {
    ga4send("moho_tv_click", {
      tv_id: TV_ID,
      page_location: window.location.href
    });
  }

  document.addEventListener("DOMContentLoaded", () => {
    const tvElement = document.getElementById("lm-tv");
    if (!tvElement) return;
    trackImpression();
    tvElement.addEventListener("click", trackClick);
  });

})();