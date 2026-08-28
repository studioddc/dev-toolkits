/**
 * StudioDDC Web Design System — Component Behaviour
 * Vanilla JavaScript only. No dependencies, no build step.
 */

(function () {
  "use strict";

  /* Mark Current Navigation Link Based on In-Page Section Focus */
  function initNavigationState() {
    var navLinks = document.querySelectorAll(".site-nav a[href^='#']");
    if (!navLinks.length) {
      return;
    }

    var sections = Array.prototype.map.call(navLinks, function (link) {
      var id = link.getAttribute("href").slice(1);
      return document.getElementById(id);
    }).filter(Boolean);

    if (!("IntersectionObserver" in window) || sections.length === 0) {
      return;
    }

    var observer = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (entry) {
          if (!entry.isIntersecting) {
            return;
          }
          navLinks.forEach(function (link) {
            var isCurrent = link.getAttribute("href") === "#" + entry.target.id;
            if (isCurrent) {
              link.setAttribute("aria-current", "page");
            } else {
              link.removeAttribute("aria-current");
            }
          });
        });
      },
      { rootMargin: "-40% 0px -55% 0px" }
    );

    sections.forEach(function (section) {
      observer.observe(section);
    });
  }

  /* Demonstrate Accessible Client-Side Form Validation */
  function initFormValidation() {
    var form = document.querySelector("[data-demo-form]");
    if (!form) {
      return;
    }

    form.addEventListener("submit", function (event) {
      event.preventDefault();

      var isValid = true;
      var fields = form.querySelectorAll("[required]");

      fields.forEach(function (field) {
        var errorId = field.id + "-error";
        var errorElement = document.getElementById(errorId);
        var fieldIsEmpty = field.value.trim() === "";

        if (fieldIsEmpty) {
          isValid = false;
          field.setAttribute("aria-invalid", "true");
          if (errorElement) {
            errorElement.textContent = "This field is required.";
          }
        } else {
          field.removeAttribute("aria-invalid");
          if (errorElement) {
            errorElement.textContent = "";
          }
        }
      });

      var statusElement = form.querySelector("[data-form-status]");
      if (statusElement) {
        statusElement.textContent = isValid
          ? "Form is valid. This is a static demonstration; no data is submitted."
          : "Please correct the highlighted fields.";
      }
    });
  }

  document.addEventListener("DOMContentLoaded", function () {
    initNavigationState();
    initFormValidation();
  });
})();
