// Shared behaviour for the Claro One architecture pages (taken from crm-v2's): Mermaid
// rendering in the current light/dark theme. A classic script (not a module) because module
// scripts are blocked when a page is opened from disk; Mermaid is pulled in by dynamic import.
(function () {
  function isDark() {
    var forced = document.documentElement.dataset.theme;
    if (forced) return forced === "dark";
    return !window.matchMedia("(prefers-color-scheme: light)").matches;
  }

  function css(name) {
    return getComputedStyle(document.documentElement).getPropertyValue(name).trim();
  }

  document.addEventListener("DOMContentLoaded", function () {
    if (!document.querySelector(".mermaid")) return;
    var mermaidReady = import("https://cdn.jsdelivr.net/npm/mermaid@11.4.1/dist/mermaid.esm.min.mjs").then(function (m) {
      var mermaid = m.default;
      mermaid.initialize({
        startOnLoad: false,
        securityLevel: "strict",
        theme: "base",
        themeVariables: {
          darkMode: isDark(),
          fontFamily: "Geist, system-ui, sans-serif",
          background: css("--surface"),
          primaryColor: css("--surface-2"),
          primaryTextColor: css("--text"),
          primaryBorderColor: css("--border"),
          lineColor: css("--muted"),
          clusterBkg: css("--surface"),
          clusterBorder: css("--border"),
          actorBkg: css("--surface-2"),
          actorBorder: css("--border"),
          actorTextColor: css("--text"),
          signalColor: css("--muted"),
          signalTextColor: css("--text"),
          noteBkgColor: css("--claro-soft"),
          noteTextColor: css("--text"),
          noteBorderColor: css("--claro"),
        },
        // Natural size, scrolling inside its box: shrinking a wide diagram to fit made labels unreadable.
        flowchart: { htmlLabels: true, curve: "basis", useMaxWidth: false },
        state: { useMaxWidth: false },
      });
      return mermaid;
    });
    mermaidReady.then(function (mermaid) {
      return mermaid.run({ nodes: document.querySelectorAll(".mermaid") });
    }).catch(function () {
      document.querySelectorAll(".mermaid").forEach(function (el) {
        el.insertAdjacentHTML("beforebegin",
          '<p class="caption">Diagram needs an internet connection to draw (Mermaid). Source shown below.</p>');
        el.style.whiteSpace = "pre"; el.classList.add("mono");
      });
    });
  });
})();
