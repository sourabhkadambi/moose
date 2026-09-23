document.addEventListener("DOMContentLoaded", function () {
  initializeNumericChecks();
  initializeCSVChecks();

  /*
   * Numerical-answer checker
   *
   * Used by:
   *   !training check ...
   */
  function initializeNumericChecks() {
    document
      .querySelectorAll(".moose-training-check")
      .forEach(function (widget) {
        const input = widget.querySelector(
          ".moose-training-answer"
        );
        const button = widget.querySelector(
          ".moose-training-submit"
        );
        const feedback = widget.querySelector(
          ".moose-training-feedback"
        );
        const reveal = widget.querySelector(
          ".moose-training-reveal"
        );

        const expected = Number(widget.dataset.answer);
        const tolerance = Number(widget.dataset.tolerance);
        const storageKey =
          "moose-training-" + widget.dataset.checkId;

        function showCompleted(message) {
          feedback.textContent = message;
          feedback.style.color = "#2e7d32";
          reveal.style.display = "inline-block";
        }

        function showFailure(message) {
          feedback.textContent = message;
          feedback.style.color = "#c62828";
          reveal.style.display = "none";
        }

        function checkAnswer() {
          const value = Number(input.value);

          if (
            input.value.trim() === "" ||
            !Number.isFinite(value)
          ) {
            showFailure("Enter a numeric value.");
            return;
          }

          const difference = Math.abs(value - expected);

          if (difference <= tolerance) {
            showCompleted("Correct. You may continue.");
            localStorage.setItem(storageKey, "complete");
          } else {
            showFailure(
              "Not yet. Check the boundary conditions and " +
                "the expected linear profile."
            );
          }
        }

        button.addEventListener("click", checkAnswer);

        input.addEventListener("keydown", function (event) {
          if (event.key === "Enter") {
            checkAnswer();
          }
        });

        if (localStorage.getItem(storageKey) === "complete") {
          showCompleted("Previously completed.");
        }
      });
  }

  /*
   * CSV-output checker
   *
   * Used by:
   *   !training csv-check ...
   */
  function initializeCSVChecks() {
    document
      .querySelectorAll(".moose-training-csv-check")
      .forEach(function (widget) {
        const upload = widget.querySelector(
          ".moose-training-csv-file"
        );
        const button = widget.querySelector(
          ".moose-training-csv-submit"
        );
        const feedback = widget.querySelector(
          ".moose-training-csv-feedback"
        );
        const results = widget.querySelector(
          ".moose-training-csv-results"
        );
        const reveal = widget.querySelector(
          ".moose-training-csv-reveal"
        );
        const nextPage = widget.querySelector(
          ".moose-training-csv-next"
        );

        let expected;

        try {
          expected = JSON.parse(
            atob(widget.dataset.expected)
          );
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
        const storageKey =
          "moose-training-" + widget.dataset.checkId;

        function showCompleted(message) {
          feedback.textContent = message;
          feedback.style.color = "#2e7d32";
          reveal.style.display = "inline-block";

          if (nextPage) {
            nextPage.style.display = "inline-block";
          }
        }

        function showFailure(message) {
          feedback.textContent = message;
          feedback.style.color = "#c62828";
          reveal.style.display = "none";

          if (nextPage) {
            nextPage.style.display = "none";
          }

          localStorage.removeItem(storageKey);
        }

        function checkSelectedFile() {
          results.replaceChildren();

          if (!upload.files || upload.files.length === 0) {
            showFailure("Select a CSV file first.");
            return;
          }

          const file = upload.files[0];
          const reader = new FileReader();

          reader.onload = function () {
            try {
              compareCSV(String(reader.result));
            } catch (error) {
              showFailure(error.message);
            }
          };

          reader.onerror = function () {
            showFailure(
              "The selected CSV file could not be read."
            );
          };

          reader.readAsText(file);
        }

        function compareCSV(text) {
          const finalRow = readFinalCSVRow(text);
          const comparisons = [];

          Object.keys(expected).forEach(function (column) {
            const expectedValue = Number(expected[column]);

            const columnExists =
              Object.prototype.hasOwnProperty.call(
                finalRow,
                column
              );

            const rawActual = columnExists
              ? finalRow[column]
              : "";

            const actualValue = Number(rawActual);

            const actualIsValid =
              columnExists &&
              rawActual.trim() !== "" &&
              Number.isFinite(actualValue);

            const difference = actualIsValid
              ? Math.abs(actualValue - expectedValue)
              : Number.NaN;

            const allowedDifference =
              absoluteTolerance +
              relativeTolerance * Math.abs(expectedValue);

            comparisons.push({
              column: column,
              expected: expectedValue,
              actual: actualIsValid
                ? actualValue
                : Number.NaN,
              difference: difference,
              tolerance: allowedDifference,
              passed:
                actualIsValid &&
                difference <= allowedDifference,
            });
          });

          renderResults(results, comparisons);

          const passed = comparisons.every(
            function (comparison) {
              return comparison.passed;
            }
          );

          if (passed) {
            showCompleted(
              "CSV output passed all required checks. " +
                "You may continue."
            );
            localStorage.setItem(storageKey, "complete");
          } else {
            showFailure(
              "The CSV did not pass all checks. " +
                "Review the results below."
            );
          }
        }

        button.addEventListener(
          "click",
          checkSelectedFile
        );

        upload.addEventListener("change", function () {
          results.replaceChildren();
          feedback.textContent = "";
          reveal.style.display = "none";

          if (nextPage) {
            nextPage.style.display = "none";
          }
        });

        if (localStorage.getItem(storageKey) === "complete") {
          showCompleted("Previously completed.");
        }
      });
  }

  /*
   * Read the header and final nonempty data row.
   */
  function readFinalCSVRow(text) {
    const lines = text
      .replace(/^\uFEFF/, "")
      .split(/\r?\n/)
      .filter(function (line) {
        return line.trim() !== "";
      });

    if (lines.length < 2) {
      throw new Error(
        "The CSV must contain a header and at least one data row."
      );
    }

    const header = parseCSVLine(lines[0]);
    const finalValues = parseCSVLine(
      lines[lines.length - 1]
    );

    if (header.length !== finalValues.length) {
      throw new Error(
        "The CSV header and final row contain different " +
          "numbers of columns."
      );
    }

    const finalRow = {};

    header.forEach(function (name, index) {
      const cleanName = name.trim();

      if (cleanName === "") {
        throw new Error(
          "The CSV contains an empty column name."
        );
      }

      if (
        Object.prototype.hasOwnProperty.call(
          finalRow,
          cleanName
        )
      ) {
        throw new Error(
          'The CSV contains a duplicate column named "' +
            cleanName +
            '".'
        );
      }

      finalRow[cleanName] = finalValues[index].trim();
    });

    return finalRow;
  }

  /*
   * Parse one CSV row, including quoted fields and escaped quotes.
   */
  function parseCSVLine(line) {
    const fields = [];
    let field = "";
    let quoted = false;

    for (
      let index = 0;
      index < line.length;
      index += 1
    ) {
      const character = line[index];

      if (character === '"') {
        if (quoted && line[index + 1] === '"') {
          field += '"';
          index += 1;
        } else {
          quoted = !quoted;
        }
      } else if (
        character === "," &&
        !quoted
      ) {
        fields.push(field.trim());
        field = "";
      } else {
        field += character;
      }
    }

    if (quoted) {
      throw new Error(
        "The CSV contains an unmatched quotation mark."
      );
    }

    fields.push(field.trim());
    return fields;
  }

  /*
   * Display one comparison row for each required CSV column.
   */
  function renderResults(container, comparisons) {
    container.replaceChildren();

    const table = document.createElement("table");
    table.classList.add("striped");

    const tableHead = document.createElement("thead");
    const headerRow = document.createElement("tr");

    [
      "Column",
      "Expected",
      "Actual",
      "Difference",
      "Tolerance",
      "Result",
    ].forEach(function (label) {
      const heading = document.createElement("th");
      heading.textContent = label;
      headerRow.appendChild(heading);
    });

    tableHead.appendChild(headerRow);
    table.appendChild(tableHead);

    const tableBody = document.createElement("tbody");

    comparisons.forEach(function (comparison) {
      const row = document.createElement("tr");

      appendCell(row, comparison.column);
      appendCell(
        row,
        displayNumber(comparison.expected)
      );
      appendCell(
        row,
        displayNumber(comparison.actual)
      );
      appendCell(
        row,
        displayNumber(comparison.difference)
      );
      appendCell(
        row,
        displayNumber(comparison.tolerance)
      );

      const resultCell = document.createElement("td");

      if (comparison.passed) {
        resultCell.textContent = "Pass";
        resultCell.style.color = "#2e7d32";
      } else {
        resultCell.textContent = "Fail";
        resultCell.style.color = "#c62828";
      }

      row.appendChild(resultCell);
      tableBody.appendChild(row);
    });

    table.appendChild(tableBody);
    container.appendChild(table);
  }

  function appendCell(row, value) {
    const cell = document.createElement("td");
    cell.textContent = value;
    row.appendChild(cell);
  }

  function displayNumber(value) {
    if (!Number.isFinite(value)) {
      return "—";
    }

    return value.toPrecision(8);
  }
});
