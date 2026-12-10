(function () {
  "use strict";

  const STORAGE_PREFIX = "moose-training-";

  // Shared development unlock code, usable as a bypass on ANY check type
  // (numeric, CSV, or placeholder) -- not just placeholder checks. Must
  // match PLACEHOLDER_UNLOCK_CODE in python/MooseDocs/extensions/training.py.
  // This is a navigation/review convenience only, not a security mechanism
  // and not a validated physics answer.
  const PLACEHOLDER_UNLOCK_CODE = "MOOSE-DEV-UNLOCK";

  function stripWrapperQuotes(value) {
    let text = String(value || "").trim();
    if (text[0] === "'" || text[0] === '"') {
      text = text.slice(1);
    }
    if (
      text[text.length - 1] === "'" ||
      text[text.length - 1] === '"'
    ) {
      text = text.slice(0, -1);
    }
    return text;
  }

  function initializeTraining() {
    initializeCollapsibleSections();
    initializeHintsAndSolutions();
    initializeSequences();
    initializeNumericChecks();
    initializePlaceholderChecks();
    initializeCSVChecks();
    initializeProgressWidgets();
  }

  function sequenceActiveKey(sequenceId) {
    return "moose-training-sequence-" + sequenceId + "-active";
  }

  function sequenceMetadataKey(completionId) {
    return "moose-training-sequence-meta-" + completionId;
  }

  function initializeSequences() {
    document
      .querySelectorAll(".moose-training-sequence")
      .forEach(initializeSequence);
  }

  function initializeSequence(sequence) {
    if (sequence.dataset.trainingInitialized === "true") {
      return;
    }

    const parent = sequence.parentNode;
    const panels = [];
    let cursor = sequence.nextSibling;

    while (cursor) {
      if (
        cursor.nodeType === Node.ELEMENT_NODE &&
        cursor.classList.contains("moose-training-substep-panel")
      ) {
        panels.push(cursor);
      } else if (cursor.nodeType === Node.ELEMENT_NODE && panels.length > 0) {
        break;
      }
      cursor = cursor.nextSibling;
    }

    if (panels.length === 0) {
      sequence.textContent =
        "The guided exercise could not be initialized because its " +
        "substep panels are missing.";
      sequence.style.color = "#c62828";
      return;
    }

    const steps = panels.map(function (panel) {
      let requirements;
      try {
        requirements = JSON.parse(atob(panel.dataset.requirements)).map(
          stripWrapperQuotes
        );
      } catch (error) {
        requirements = [];
      }

      const controls = document.createElement("div");
      const previous = document.createElement("button");
      const next = document.createElement("button");
      const guidance = document.createElement("p");

      panel.id = panel.dataset.substepId;
      panel.style.display = "";
      panel.hidden = true;
      controls.className = "moose-training-substep-controls";
      controls.style.marginTop = "1.5rem";

      previous.type = "button";
      previous.className = "btn-flat moose-training-substep-previous";
      previous.textContent = "Previous substep";

      next.type = "button";
      next.className = "btn moose-training-substep-next";
      next.style.marginLeft = "0.5rem";

      guidance.className = "moose-training-substep-guidance";
      guidance.setAttribute("aria-live", "polite");

      controls.appendChild(previous);
      controls.appendChild(next);
      controls.appendChild(guidance);
      panel.appendChild(controls);

      return {
        id: panel.dataset.substepId,
        title: stripWrapperQuotes(panel.dataset.title),
        requirements: requirements,
        panel: panel,
        previous: previous,
        next: next,
        guidance: guidance,
      };
    });

    sequence.replaceChildren();
    sequence.dataset.trainingInitialized = "true";

    const sequenceId = stripWrapperQuotes(sequence.dataset.sequenceId);
    const completionId = stripWrapperQuotes(sequence.dataset.completionId);
    const title = document.createElement("h3");
    const status = document.createElement("p");
    const navigation = document.createElement("div");
    const introduction = document.createElement("div");
    const begin = document.createElement("button");
    const completion = document.createElement("div");
    const completionText = document.createElement("p");
    const completionNext = document.createElement("a");
    const showSummaryButtons = [];
    let activeIndex = null;

    const legacyFirst = stripWrapperQuotes(sequence.dataset.legacyFirst);
    if (
      legacyFirst &&
      localStorage.getItem(completionKey(legacyFirst)) !== null
    ) {
      steps[0].requirements.forEach(function (requirement) {
        if (localStorage.getItem(completionKey(requirement)) === null) {
          localStorage.setItem(completionKey(requirement), "completed");
        }
      });
    }

    title.textContent = stripWrapperQuotes(sequence.dataset.title);
    status.className = "moose-training-sequence-status";
    status.setAttribute("aria-live", "polite");

    navigation.className = "moose-training-sequence-navigation";
    navigation.setAttribute("aria-label", "Exercise substeps");
    navigation.style.display = "flex";
    navigation.style.flexWrap = "wrap";
    navigation.style.gap = "0.5rem";
    navigation.style.margin = "1rem 0";

    introduction.className = "moose-training-sequence-introduction";
    const introductionText = document.createElement("p");
    introductionText.textContent =
      "Work through one substep at a time. Completed substeps remain " +
      "available for review.";
    begin.type = "button";
    begin.className = "btn moose-training-sequence-begin";
    begin.textContent = "Begin Substep 1";
    introduction.appendChild(introductionText);
    introduction.appendChild(begin);

    completion.className = "moose-training-sequence-completion";
    completion.hidden = true;
    completionText.textContent =
      "This exercise is complete. All substeps have been recorded in this browser.";
    completionText.style.color = "#2e7d32";
    completion.appendChild(completionText);

    if (sequence.dataset.nextPage) {
      completionNext.href = sequence.dataset.nextPage;
      completionNext.className = "btn";
      completionNext.textContent = sequence.dataset.nextLabel;
      completion.appendChild(completionNext);
    }

    sequence.appendChild(title);
    sequence.appendChild(status);
    sequence.appendChild(navigation);
    sequence.appendChild(introduction);
    sequence.appendChild(completion);

    const resetExercise = document.createElement("button");
    resetExercise.type = "button";
    resetExercise.className = "btn-flat moose-training-sequence-reset";
    resetExercise.textContent = "Reset this exercise";
    resetExercise.style.display = "none";
    resetExercise.addEventListener("click", function () {
      const confirmed = window.confirm(
        "Reset the saved progress of this exercise in this browser?"
      );
      if (!confirmed) {
        return;
      }
      steps.forEach(function (step) {
        step.requirements.forEach(function (checkId) {
          localStorage.removeItem(completionKey(checkId));
        });
      });
      localStorage.removeItem(completionKey(completionId));
      if (legacyFirst) {
        localStorage.removeItem(completionKey(legacyFirst));
      }
      localStorage.removeItem(sequenceActiveKey(sequenceId));
      try {
        window.location.hash = "";
        window.location.reload();
      } catch (error) {
        document.dispatchEvent(
          new CustomEvent("moose-training-progress-changed")
        );
      }
    });
    sequence.appendChild(resetExercise);

    const metadata = {
      sequenceId: sequenceId,
      legacyFirst: legacyFirst,
      requirements: steps.reduce(function (all, step) {
        return all.concat(step.requirements);
      }, []),
    };
    localStorage.setItem(
      sequenceMetadataKey(completionId),
      JSON.stringify(metadata)
    );

    function isStepComplete(step) {
      return step.requirements.length > 0 && step.requirements.every(
        function (checkId) {
          return localStorage.getItem(completionKey(checkId)) !== null;
        }
      );
    }

    function isStepUnlocked(index) {
      return index === 0 || steps.slice(0, index).every(isStepComplete);
    }

    function isSequenceComplete() {
      return localStorage.getItem(completionKey(completionId)) !== null;
    }

    function setHash(value) {
      if (window.history && window.history.replaceState) {
        window.history.replaceState(null, "", "#" + value);
      }
    }

    function showStep(index) {
      if (!isStepUnlocked(index)) {
        return;
      }
      activeIndex = index;
      localStorage.setItem(sequenceActiveKey(sequenceId), String(index));
      setHash(steps[index].id);
      update();
      steps[index].panel.scrollIntoView({behavior: "smooth", block: "start"});
    }

    function showCompletionSummary() {
      activeIndex = null;
      localStorage.removeItem(sequenceActiveKey(sequenceId));
      setHash(sequenceId + "-complete");
      update();
      sequence.scrollIntoView({behavior: "smooth", block: "start"});
    }

    steps.forEach(function (step, index) {
      const navigationButton = document.createElement("button");
      navigationButton.type = "button";
      navigationButton.className = "btn-flat";
      navigationButton.addEventListener("click", function () {
        showStep(index);
      });
      navigation.appendChild(navigationButton);
      step.navigationButton = navigationButton;

      step.previous.addEventListener("click", function () {
        showStep(index - 1);
      });

      step.next.addEventListener("click", function () {
        if (!isStepComplete(step)) {
          return;
        }
        if (index + 1 < steps.length) {
          showStep(index + 1);
        } else if (!isSequenceComplete()) {
          markCompleted(completionId);
          showCompletionSummary();
        } else {
          showCompletionSummary();
        }
      });

      const showSummary = document.createElement("button");
      showSummary.type = "button";
      showSummary.className = "btn-flat";
      showSummary.textContent = "Show completion summary";
      showSummary.style.display = "none";
      showSummary.addEventListener("click", showCompletionSummary);
      step.panel.appendChild(showSummary);
      showSummaryButtons.push(showSummary);
    });

    function update() {
      const completedCount = steps.filter(isStepComplete).length;
      let overallComplete = isSequenceComplete();

      if (overallComplete && completedCount !== steps.length) {
        localStorage.removeItem(completionKey(completionId));
        overallComplete = false;
      }

      status.textContent =
        completedCount + " of " + steps.length + " substeps completed.";
      status.style.color = overallComplete ? "#2e7d32" : "";

      steps.forEach(function (step, index) {
        const stepComplete = isStepComplete(step);
        const unlocked = isStepUnlocked(index);
        const active = activeIndex === index;

        step.navigationButton.disabled = !unlocked;
        step.navigationButton.textContent =
          (stepComplete ? "✓ " : "") + (index + 1) + ". " + step.title;
        step.navigationButton.classList.toggle("disabled", !unlocked);
        step.panel.hidden = !active;
        step.previous.style.display = index === 0 ? "none" : "inline-block";

        if (stepComplete) {
          step.guidance.textContent = "Substep complete.";
          step.guidance.style.color = "#2e7d32";
          step.next.style.display = "inline-block";
          step.next.textContent =
            index + 1 < steps.length
              ? "Continue to Substep " + (index + 2)
              : overallComplete
                ? "Show completion summary"
                : "Complete this exercise";
        } else {
          step.guidance.textContent =
            "Complete the required check" +
            (step.requirements.length === 1 ? "" : "s") +
            " to continue.";
          step.guidance.style.color = "";
          step.next.style.display = "none";
        }

        showSummaryButtons[index].style.display =
          overallComplete && index + 1 < steps.length
            ? "inline-block"
            : "none";
      });

      introduction.hidden = activeIndex !== null || overallComplete;
      completion.hidden = !overallComplete || activeIndex !== null;
      resetExercise.style.display =
        completedCount > 0 || overallComplete ? "inline-block" : "none";
    }

    begin.addEventListener("click", function () {
      showStep(0);
    });

    document.addEventListener("moose-training-progress-changed", update);

    const hash = window.location.hash.replace(/^#/, "");
    const hashIndex = steps.findIndex(function (step) {
      return step.id === hash;
    });
    const storedValue = localStorage.getItem(sequenceActiveKey(sequenceId));
    const storedIndex = storedValue === null ? null : Number(storedValue);

    if (isSequenceComplete()) {
      activeIndex = hashIndex >= 0 && isStepUnlocked(hashIndex)
        ? hashIndex
        : null;
    } else if (hashIndex >= 0 && isStepUnlocked(hashIndex)) {
      activeIndex = hashIndex;
    } else if (
      storedIndex !== null &&
      Number.isInteger(storedIndex) &&
      storedIndex >= 0 &&
      storedIndex < steps.length &&
      isStepUnlocked(storedIndex)
    ) {
      activeIndex = storedIndex;
    }

    update();
  }

  function initializeCollapsibleSections() {
    [
      "See MOOSE systems and objects used",
      "See parameters available for the required object",
      "Common foundation",
      "Graduate track",
      "Professional track",
    ].forEach(function (label) {
      const heading = Array.from(document.querySelectorAll("h2")).find(
        function (candidate) {
          return candidate.textContent.indexOf(label) !== -1;
        }
      );

      if (!heading || heading.dataset.trainingCollapsible === "true") {
        return;
      }

      const details = document.createElement("details");
      const summary = document.createElement("summary");
      const parent = heading.parentNode;
      const headingId = heading.id;

      details.className = "moose-training-collapsible card-panel";
      details.style.padding = "0.75rem 1rem";
      details.style.margin = "1rem 0";
      summary.textContent = label;
      summary.style.cursor = "pointer";
      summary.style.fontWeight = "600";
      if (headingId) {
        summary.id = headingId;
      }

      parent.insertBefore(details, heading);
      details.appendChild(summary);

      let node = heading.nextSibling;
      heading.remove();
      while (
        node &&
        !(node.nodeType === Node.ELEMENT_NODE && node.tagName === "H2")
      ) {
        const next = node.nextSibling;
        details.appendChild(node);
        node = next;
      }

      summary.dataset.trainingCollapsible = "true";

      if (Object.prototype.hasOwnProperty.call(TRACK_ICONS, label)) {
        enhanceTrackSummary(details, summary, label);
      }
    });
  }

  // Inline SVG icons for the three track headings (no icon font needed).
  const TRACK_ICONS = {
    "Common foundation":
      '<polyline points="4,20 4,15 9,15 9,10 14,10 14,5 20,5"/>',
    "Graduate track":
      '<polyline points="3,4 3,20 21,20"/>' +
      '<polyline points="6,16 10,11 14,13 20,6"/>',
    "Professional track":
      '<rect x="3" y="7" width="18" height="13" rx="2"/>' +
      '<path d="M8 7V5a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/>',
  };

  function svgIcon(body, size) {
    return (
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" ' +
      'width="' + size + '" height="' + size + '" fill="none" ' +
      'stroke="currentColor" stroke-width="2" stroke-linecap="round" ' +
      'stroke-linejoin="round" aria-hidden="true">' + body + "</svg>"
    );
  }

  function ensureTrackSummaryStyles() {
    if (document.getElementById("moose-training-track-styles")) {
      return;
    }
    const style = document.createElement("style");
    style.id = "moose-training-track-styles";
    style.textContent =
      "summary.moose-training-track-summary{list-style:none;}" +
      "summary.moose-training-track-summary::-webkit-details-marker" +
      "{display:none;}" +
      ".moose-training-track-chevron{transition:transform 0.2s;}" +
      "details[open]>summary .moose-training-track-chevron" +
      "{transform:rotate(180deg);}";
    document.head.appendChild(style);
  }

  // Turns a collapsed track's plain-title summary into a compact overview:
  // icon, title, the section's own one-line description, a live
  // "X of N completed" count with a slim bar, and an expand chevron. The
  // description and counts are read from the section's existing content
  // and progress widget, so no markdown changes are needed.
  function enhanceTrackSummary(details, summary, label) {
    ensureTrackSummaryStyles();

    let description = null;
    let child = summary.nextSibling;
    while (child) {
      if (child.nodeType === Node.ELEMENT_NODE) {
        if (child.tagName === "P") {
          description = child;
        }
        break;
      }
      child = child.nextSibling;
    }

    const widget = details.querySelector(".moose-training-progress");
    let items = null;
    if (widget) {
      try {
        items = JSON.parse(atob(widget.dataset.items));
      } catch (error) {
        items = null;
      }
    }

    summary.textContent = "";
    summary.className = "moose-training-track-summary";
    summary.style.fontWeight = "";

    const row = document.createElement("div");
    row.style.display = "flex";
    row.style.alignItems = "center";
    row.style.gap = "14px";

    const icon = document.createElement("span");
    icon.className = "moose-training-track-icon";
    icon.style.display = "flex";
    icon.style.alignItems = "center";
    icon.style.justifyContent = "center";
    icon.style.flexShrink = "0";
    icon.style.width = "40px";
    icon.style.height = "40px";
    icon.style.borderRadius = "8px";
    icon.style.background = "#e3f2fd";
    icon.style.color = "#1565c0";
    icon.innerHTML = svgIcon(TRACK_ICONS[label], 22);

    const body = document.createElement("div");
    body.style.flex = "1";
    body.style.minWidth = "0";

    const titleRow = document.createElement("div");
    titleRow.style.display = "flex";
    titleRow.style.justifyContent = "space-between";
    titleRow.style.alignItems = "baseline";
    titleRow.style.gap = "12px";

    const title = document.createElement("span");
    title.className = "moose-training-track-title";
    title.style.fontWeight = "600";
    title.textContent = label;

    const count = document.createElement("span");
    count.className = "moose-training-track-count";
    count.style.fontSize = "0.85em";
    count.style.color = "#757575";
    count.style.whiteSpace = "nowrap";

    titleRow.appendChild(title);
    titleRow.appendChild(count);
    body.appendChild(titleRow);

    if (description) {
      description.className = "moose-training-track-description";
      description.style.margin = "2px 0 6px";
      description.style.fontSize = "0.9em";
      description.style.color = "#616161";
      body.appendChild(description);
    }

    const track = document.createElement("div");
    track.style.height = "3px";
    track.style.borderRadius = "2px";
    track.style.background = "#e0e0e0";
    const fill = document.createElement("div");
    fill.className = "moose-training-track-bar";
    fill.style.height = "3px";
    fill.style.borderRadius = "2px";
    fill.style.background = "#26a69a";
    fill.style.width = "0%";
    track.appendChild(fill);
    body.appendChild(track);

    const chevron = document.createElement("span");
    chevron.className = "moose-training-track-chevron";
    chevron.style.flexShrink = "0";
    chevron.style.color = "#757575";
    chevron.innerHTML = svgIcon('<polyline points="6,9 12,15 18,9"/>', 22);

    row.appendChild(icon);
    row.appendChild(body);
    row.appendChild(chevron);
    summary.appendChild(row);

    function update() {
      if (!items || items.length === 0) {
        count.textContent = "";
        track.style.display = "none";
        return;
      }
      const completed = items.filter(function (checkId) {
        return localStorage.getItem(completionKey(checkId)) !== null;
      }).length;
      count.textContent = completed + " of " + items.length + " completed";
      fill.style.width = Math.round((100 * completed) / items.length) + "%";
    }

    update();
    document.addEventListener("moose-training-progress-changed", update);
  }

  // Hints and solutions inside a substep.
  //
  // All blocks with class "moose-training-hint" in a substep are gathered into
  // one collapsed "Hint" box that the learner can open at any time. A block
  // with class "moose-training-solution" becomes a collapsed "Solution" box
  // that stays hidden until every check required by its substep has been
  // passed.
  function initializeHintsAndSolutions() {
    document
      .querySelectorAll(".moose-training-substep-panel")
      .forEach(function (panel) {
        let requirements;
        try {
          requirements = JSON.parse(atob(panel.dataset.requirements)).map(
            stripWrapperQuotes
          );
        } catch (error) {
          requirements = [];
        }

        const hints = Array.from(
          panel.querySelectorAll(".moose-training-hint")
        );
        if (hints.length > 0) {
          const hintBox = wrapTrainingBox(
            hints[0],
            "Hint",
            "moose-training-hint-box"
          );
          if (hintBox) {
            hints.slice(1).forEach(function (block) {
              hintBox.appendChild(block);
              block.dataset.trainingBox = "true";
            });
          }
        }

        const solutions = [];
        panel
          .querySelectorAll(".moose-training-solution")
          .forEach(function (block) {
            const box = wrapTrainingBox(
              block,
              "Solution",
              "moose-training-solution-box"
            );
            if (box) {
              solutions.push(box);
            }
          });

        if (solutions.length === 0) {
          return;
        }

        const locked = document.createElement("p");
        locked.className = "moose-training-solution-locked";
        locked.textContent =
          "The solution for this substep opens after its check is passed.";
        locked.style.color = "#666";
        locked.style.fontSize = "0.9em";
        solutions[0].parentNode.insertBefore(locked, solutions[0]);

        function update() {
          const complete =
            requirements.length > 0 &&
            requirements.every(function (checkId) {
              return localStorage.getItem(completionKey(checkId)) !== null;
            });

          solutions.forEach(function (box) {
            box.hidden = !complete;
            if (!complete) {
              box.open = false;
            }
          });
          locked.hidden = complete;
        }

        document.addEventListener("moose-training-progress-changed", update);
        update();
      });
  }

  function wrapTrainingBox(block, label, className) {
    if (block.dataset.trainingBox === "true") {
      return null;
    }

    const details = document.createElement("details");
    const summary = document.createElement("summary");
    details.className = "moose-training-collapsible card-panel " + className;
    details.style.padding = "0.75rem 1rem";
    details.style.margin = "1rem 0";
    summary.textContent = label;
    summary.style.cursor = "pointer";
    summary.style.fontWeight = "600";

    block.parentNode.insertBefore(details, block);
    details.appendChild(summary);
    details.appendChild(block);
    block.dataset.trainingBox = "true";
    return details;
  }

  function completionKey(checkId) {
    return STORAGE_PREFIX + checkId;
  }

  function markCompleted(checkId) {
    localStorage.setItem(completionKey(checkId), "completed");
    document.dispatchEvent(
      new CustomEvent("moose-training-progress-changed")
    );
  }

  function clearCompletion(checkId) {
    localStorage.removeItem(completionKey(checkId));
    document.dispatchEvent(
      new CustomEvent("moose-training-progress-changed")
    );
  }

  function resetTrainingItem(checkId) {
    localStorage.removeItem(completionKey(checkId));

    const metadataKey = sequenceMetadataKey(checkId);
    const storedMetadata = localStorage.getItem(metadataKey);
    if (!storedMetadata) {
      return;
    }

    try {
      const metadata = JSON.parse(storedMetadata);
      metadata.requirements.forEach(function (requirement) {
        localStorage.removeItem(completionKey(requirement));
      });
      if (metadata.legacyFirst) {
        localStorage.removeItem(completionKey(metadata.legacyFirst));
      }
      localStorage.removeItem(sequenceActiveKey(metadata.sequenceId));
      localStorage.removeItem(metadataKey);
    } catch (error) {
      localStorage.removeItem(metadataKey);
    }
  }

  function initializeNumericChecks() {
    document
      .querySelectorAll(".moose-training-check")
      .forEach(function (widget) {
        const input = widget.querySelector(".moose-training-answer");
        const button = widget.querySelector(".moose-training-submit");
        const feedback = widget.querySelector(".moose-training-feedback");
        const reveal = widget.querySelector(".moose-training-reveal");
        const expected = Number(widget.dataset.answer);
        const tolerance = Number(widget.dataset.tolerance);
        const checkId = widget.dataset.checkId;

        if (!input || !button || !feedback) {
          console.error("A numeric training widget could not be initialized.");
          return;
        }

        function showCompleted(message, persist) {
          feedback.textContent = message;
          feedback.style.color = "#2e7d32";
          if (reveal) {
            reveal.style.display = "inline-block";
          }
          if (persist) {
            markCompleted(checkId);
          }
        }

        function showFailure(message) {
          feedback.textContent = message;
          feedback.style.color = "#c62828";
          if (reveal) {
            reveal.style.display = "none";
          }
          clearCompletion(checkId);
        }

        function checkAnswer() {
          const entered = input.value.trim();

          if (
            entered !== "" &&
            entered.toUpperCase() === PLACEHOLDER_UNLOCK_CODE.toUpperCase()
          ) {
            showCompleted(
              "Unlock code accepted. This substep has been marked " +
                "complete for navigation purposes only \u2014 no physics " +
                "answer has been validated here.",
              true
            );
            return;
          }

          const value = Number(entered);

          if (entered === "" || !Number.isFinite(value)) {
            showFailure("Enter a numeric value.");
            return;
          }

          if (Math.abs(value - expected) <= tolerance) {
            showCompleted(
              "Correct. This exercise has been recorded as complete.",
              true
            );
          } else {
            showFailure("That value is outside the allowed tolerance.");
          }
        }

        button.addEventListener("click", checkAnswer);
        input.addEventListener("keydown", function (event) {
          if (event.key === "Enter") {
            checkAnswer();
          }
        });

        if (localStorage.getItem(completionKey(checkId)) !== null) {
          showCompleted("Previously completed.", false);
        }
      });
  }

  function initializePlaceholderChecks() {
    document
      .querySelectorAll(".moose-training-placeholder-check")
      .forEach(function (widget) {
        const input = widget.querySelector(
          ".moose-training-placeholder-answer"
        );
        const button = widget.querySelector(
          ".moose-training-placeholder-submit"
        );
        const feedback = widget.querySelector(
          ".moose-training-placeholder-feedback"
        );
        const reveal = widget.querySelector(
          ".moose-training-placeholder-reveal"
        );
        const expectedCode = stripWrapperQuotes(
          widget.dataset.code || PLACEHOLDER_UNLOCK_CODE
        );
        const checkId = widget.dataset.checkId;

        if (!input || !button || !feedback) {
          console.error(
            "A placeholder training widget could not be initialized."
          );
          return;
        }

        function showCompleted(message, persist) {
          feedback.textContent = message;
          feedback.style.color = "#2e7d32";
          if (reveal) {
            reveal.style.display = "inline-block";
          }
          if (persist) {
            markCompleted(checkId);
          }
        }

        function showFailure(message) {
          feedback.textContent = message;
          feedback.style.color = "#c62828";
          if (reveal) {
            reveal.style.display = "none";
          }
          clearCompletion(checkId);
        }

        function checkCode() {
          const entered = input.value.trim();

          if (entered === "") {
            showFailure("Enter the development unlock code.");
            return;
          }

          if (entered.toUpperCase() === expectedCode.toUpperCase()) {
            showCompleted(
              "Unlock code accepted. This substep has been marked " +
                "complete for navigation purposes only \u2014 no physics " +
                "answer has been validated here.",
              true
            );
          } else {
            showFailure("That code was not recognized.");
          }
        }

        button.addEventListener("click", checkCode);
        input.addEventListener("keydown", function (event) {
          if (event.key === "Enter") {
            checkCode();
          }
        });

        if (localStorage.getItem(completionKey(checkId)) !== null) {
          showCompleted(
            "Previously completed (placeholder unlock).",
            false
          );
        }
      });
  }

  function initializeCSVChecks() {
    document
      .querySelectorAll(".moose-training-csv-check")
      .forEach(function (widget) {
        const upload = widget.querySelector(".moose-training-csv-file");
        const codeInput = widget.querySelector(".moose-training-csv-code");
        const button = widget.querySelector(".moose-training-csv-submit");
        const feedback = widget.querySelector(
          ".moose-training-csv-feedback"
        );
        const results = widget.querySelector(".moose-training-csv-results");
        const reveal = widget.querySelector(".moose-training-csv-reveal");
        const nextPage = widget.querySelector(".moose-training-csv-next");
        const checkId = widget.dataset.checkId;

        if (!upload || !button || !feedback || !results) {
          console.error("A CSV training widget could not be initialized.");
          if (feedback) {
            feedback.textContent =
              "The CSV checker could not be initialized. Reload this page.";
            feedback.style.color = "#c62828";
          }
          return;
        }

        widget.dataset.trainingInitialized = "true";
        button.disabled = false;

        let expected;
        try {
          expected = JSON.parse(atob(widget.dataset.expected));
        } catch (error) {
          feedback.textContent =
            "The expected CSV data could not be loaded.";
          feedback.style.color = "#c62828";
          button.disabled = true;
          return;
        }

        const absoluteTolerance = Number(
          widget.dataset.absoluteTolerance
        );
        const relativeTolerance = Number(
          widget.dataset.relativeTolerance
        );

        function showCompleted(message, persist) {
          feedback.textContent = message;
          feedback.style.color = "#2e7d32";
          if (reveal) {
            reveal.style.display = "inline-block";
          }
          if (nextPage) {
            nextPage.style.display = "inline-block";
          }
          if (persist) {
            markCompleted(checkId);
          }
        }

        function showFailure(message) {
          feedback.textContent = message;
          feedback.style.color = "#c62828";
          if (reveal) {
            reveal.style.display = "none";
          }
          if (nextPage) {
            nextPage.style.display = "none";
          }
          clearCompletion(checkId);
        }

        function checkSelectedFile() {
          results.replaceChildren();

          const enteredCode = codeInput ? codeInput.value.trim() : "";
          if (
            enteredCode !== "" &&
            enteredCode.toUpperCase() === PLACEHOLDER_UNLOCK_CODE.toUpperCase()
          ) {
            showCompleted(
              "Unlock code accepted. This substep has been marked " +
                "complete for navigation purposes only \u2014 no physics " +
                "answer has been validated here.",
              true
            );
            return;
          }

          if (!upload.files || upload.files.length === 0) {
            showFailure(
              "Select a CSV file, or enter the development unlock code."
            );
            return;
          }

          const file = upload.files[0];
          const reader = new FileReader();

          feedback.textContent = "Reading and checking the selected CSV file…";
          feedback.style.color = "";
          button.disabled = true;

          reader.onload = function () {
            try {
              compareCSV(String(reader.result));
            } catch (error) {
              showFailure(error.message);
            } finally {
              button.disabled = false;
            }
          };

          reader.onerror = function () {
            showFailure("The selected CSV file could not be read.");
            button.disabled = false;
          };

          reader.readAsText(file);
        }

        function compareCSV(text) {
          const finalRow = readFinalCSVRow(text);
          const comparisons = [];
          let passed = true;

          Object.keys(expected).forEach(function (name) {
            if (!Object.prototype.hasOwnProperty.call(finalRow, name)) {
              comparisons.push({
                name: name,
                expected: expected[name],
                actual: "missing",
                difference: "—",
                passed: false,
              });
              passed = false;
              return;
            }

            const actual = Number(finalRow[name]);
            const target = Number(expected[name]);
            const difference = Math.abs(actual - target);
            const allowed =
              absoluteTolerance + relativeTolerance * Math.abs(target);
            const itemPassed =
              Number.isFinite(actual) && difference <= allowed;

            comparisons.push({
              name: name,
              expected: target,
              actual: actual,
              difference: difference,
              passed: itemPassed,
            });
            passed = passed && itemPassed;
          });

          renderComparisons(results, comparisons);

          if (passed) {
            showCompleted(
              "CSV output passed all required checks. You may continue.",
              true
            );
          } else {
            showFailure(
              "One or more CSV values did not pass. Review the table below."
            );
          }
        }

        button.addEventListener("click", checkSelectedFile);

        if (localStorage.getItem(completionKey(checkId)) !== null) {
          showCompleted("Previously completed.", false);
        }
      });
  }

  function initializeProgressWidgets() {
    const widgets = Array.from(
      document.querySelectorAll(".moose-training-progress")
    );

    widgets.forEach(function (widget) {
      let items;
      const status = widget.querySelector(
        ".moose-training-progress-status"
      );
      const meter = widget.querySelector(
        ".moose-training-progress-meter"
      );
      const bar = widget.querySelector(".moose-training-progress-bar");
      const reset = widget.querySelector(
        ".moose-training-progress-reset"
      );

      try {
        items = JSON.parse(atob(widget.dataset.items));
      } catch (error) {
        status.textContent = "Training progress could not be loaded.";
        status.style.color = "#c62828";
        return;
      }

      function update() {
        const completed = items.filter(function (checkId) {
          return localStorage.getItem(completionKey(checkId)) !== null;
        }).length;
        const percentage = Math.round((100 * completed) / items.length);

        bar.style.width = percentage + "%";
        meter.setAttribute("aria-valuenow", String(percentage));
        reset.style.display = completed > 0 ? "inline-block" : "none";

        if (percentage === 100) {
          status.textContent =
            "Track complete — " + completed + " of " + items.length +
            " exercises completed (100%).";
          status.style.color = "#2e7d32";
        } else {
          status.textContent =
            completed + " of " + items.length + " exercises completed (" +
            percentage + "%).";
          status.style.color = "";
        }
      }

      reset.addEventListener("click", function () {
        const confirmed = window.confirm(
          "Reset the saved completion state for this track in this browser?"
        );
        if (!confirmed) {
          return;
        }

        items.forEach(resetTrainingItem);
        document.dispatchEvent(
          new CustomEvent("moose-training-progress-changed")
        );
      });

      document.addEventListener(
        "moose-training-progress-changed",
        update
      );
      update();
    });
  }

  function readFinalCSVRow(text) {
    const rows = parseCSV(text).filter(function (row) {
      return row.some(function (cell) {
        return cell.trim() !== "";
      });
    });

    if (rows.length < 2) {
      throw new Error("The selected CSV file has no data rows.");
    }

    const headers = rows[0].map(function (header, index) {
      const cleaned = header.trim();
      return index === 0 ? cleaned.replace(/^\uFEFF/, "") : cleaned;
    });
    const values = rows[rows.length - 1];
    const finalRow = {};

    headers.forEach(function (header, index) {
      finalRow[header] = index < values.length ? values[index].trim() : "";
    });

    return finalRow;
  }

  function parseCSV(text) {
    const rows = [];
    let row = [];
    let field = "";
    let quoted = false;

    for (let index = 0; index < text.length; index += 1) {
      const character = text[index];

      if (quoted) {
        if (character === '"') {
          if (text[index + 1] === '"') {
            field += '"';
            index += 1;
          } else {
            quoted = false;
          }
        } else {
          field += character;
        }
      } else if (character === '"') {
        quoted = true;
      } else if (character === ",") {
        row.push(field);
        field = "";
      } else if (character === "\n") {
        row.push(field.replace(/\r$/, ""));
        rows.push(row);
        row = [];
        field = "";
      } else {
        field += character;
      }
    }

    if (quoted) {
      throw new Error("The selected CSV file contains an unclosed quote.");
    }

    if (field !== "" || row.length > 0) {
      row.push(field.replace(/\r$/, ""));
      rows.push(row);
    }

    return rows;
  }

  function renderComparisons(target, comparisons) {
    const table = document.createElement("table");
    const header = document.createElement("thead");
    const headerRow = document.createElement("tr");
    const body = document.createElement("tbody");

    ["Column", "Your value", "Result"]
      .forEach(function (label) {
        const cell = document.createElement("th");
        cell.textContent = label;
        headerRow.appendChild(cell);
      });

    header.appendChild(headerRow);
    table.appendChild(header);

    comparisons.forEach(function (comparison) {
      const row = document.createElement("tr");
      const values = [
        comparison.name,
        formatValue(comparison.actual),
        comparison.passed ? "Pass" : "Fail",
      ];

      values.forEach(function (value) {
        const cell = document.createElement("td");
        cell.textContent = value;
        row.appendChild(cell);
      });

      row.style.color = comparison.passed ? "#2e7d32" : "#c62828";
      body.appendChild(row);
    });

    table.appendChild(body);
    target.replaceChildren(table);
  }

  function formatValue(value) {
    if (typeof value === "number" && Number.isFinite(value)) {
      return value.toPrecision(10).replace(/\.?0+$/, "");
    }
    return String(value);
  }
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", initializeTraining, {
      once: true,
    });
  } else {
    initializeTraining();
  }
})();
