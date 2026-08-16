import Foundation

enum PromotionBannerScript {
    static let source = """
    (function () {
      "use strict";
      if (window.__chatgptWebShellPromotionSuppressionInstalled) return;
      window.__chatgptWebShellPromotionSuppressionInstalled = true;

      if (!/(^|\\.)chatgpt\\.com$/i.test(location.hostname)) return;

      const promotionPhrase = /在\\s*[“\"]?chatgpt[”\"]?\\s*app\\s*中打开|open\\s+in\\s+(?:the\\s+)?chatgpt\\s+app/i;
      const openAction = /^(打开|open)$/i;
      const hiddenAttribute = "data-chatgpt-web-shell-promotion-hidden";

      function compactText(element) {
        const text = (element.innerText || element.textContent || "").replace(/\\s+/g, " ").trim();
        return text.length <= 320 ? text : "";
      }

      function isInConversation(element) {
        return Boolean(element.closest("[data-message-author-role], [data-testid*='conversation'], main article"));
      }

      function hasOpenControl(container) {
        return Array.from(container.querySelectorAll("button, a")).some(function (control) {
          return openAction.test(compactText(control));
        });
      }

      function promotionContainerFrom(node) {
        let candidate = node;
        const topLimit = Math.min(window.innerHeight * 0.30, 300);

        for (let level = 0; level < 6 && candidate.parentElement; level += 1) {
          const box = candidate.getBoundingClientRect();
          const text = compactText(candidate);
          if (box.width >= window.innerWidth * 0.68 && box.top <= topLimit && box.bottom > 0 &&
              box.height >= 36 && box.height <= 260 && text.length <= 320 && hasOpenControl(candidate)) {
            return candidate;
          }
          candidate = candidate.parentElement;
        }
        return null;
      }

      function suppressPromotion() {
        const topLimit = Math.min(window.innerHeight * 0.30, 300);
        const nodes = Array.from(document.querySelectorAll("body *"));
        for (const node of nodes) {
          if (node.getAttribute(hiddenAttribute) === "true") continue;
          const text = compactText(node);
          const box = node.getBoundingClientRect();
          if (!text || !promotionPhrase.test(text) || box.top < -4 || box.top > topLimit) continue;

          const container = promotionContainerFrom(node);
          if (!container || isInConversation(container)) continue;
          container.setAttribute(hiddenAttribute, "true");
          container.style.setProperty("display", "none", "important");
          container.style.setProperty("margin", "0", "important");
          container.style.setProperty("padding", "0", "important");
        }
      }

      let scheduled = false;
      function scheduleSuppression() {
        if (scheduled) return;
        scheduled = true;
        requestAnimationFrame(function () {
          scheduled = false;
          suppressPromotion();
        });
      }

      new MutationObserver(scheduleSuppression).observe(document.documentElement, {
        childList: true,
        subtree: true
      });
      window.addEventListener("load", scheduleSuppression, { once: true });
      scheduleSuppression();
    })();
    """
}

enum PromotionBannerDiagnostics {
    #if DEBUG
    static let source = """
    (function () {
      if (!/(^|\\.)chatgpt\\.com$/i.test(location.hostname)) return [];
      const phrase = /在\\s*[“\"]?chatgpt[”\"]?\\s*app\\s*中打开|open\\s+in\\s+(?:the\\s+)?chatgpt\\s+app/i;
      const limit = Math.min(window.innerHeight * 0.30, 300);
      return Array.from(document.querySelectorAll("body *"))
        .filter(function (node) {
          const box = node.getBoundingClientRect();
          const text = (node.innerText || node.textContent || "").replace(/\\s+/g, " ").trim();
          return box.top >= -4 && box.top <= limit && text.length <= 180 && phrase.test(text);
        })
        .slice(0, 5)
        .map(function (node) {
          return {
            tag: node.tagName,
            role: node.getAttribute("role"),
            ariaLabel: node.getAttribute("aria-label"),
            classNames: Array.from(node.classList).slice(0, 6),
            text: (node.innerText || node.textContent || "").replace(/\\s+/g, " ").trim().slice(0, 180)
          };
        });
    })();
    """
    #endif
}

