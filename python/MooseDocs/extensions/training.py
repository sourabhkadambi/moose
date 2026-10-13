import base64
import csv
import json
import os

import MooseDocs
from MooseDocs import common
from MooseDocs.base import components, renderers
from MooseDocs.extensions import command
from MooseDocs.tree import html, tokens


TrainingCheck = tokens.newToken(
    "TrainingCheck",
    check_id="",
    question="",
    answer=0.0,
    tolerance=0.0,
    reveal="",
)

# Shared default unlock code for placeholder checks. This is a navigation
# convenience ONLY, not a security mechanism or a validated physics check.
# It is used for substeps whose real gold value depends on a MOOSE solve
# that has not been run and verified yet. Search the codebase for
# "PLACEHOLDER_UNLOCK_CODE" before removing a placeholder check, to confirm
# a real check has been substituted in its place.
PLACEHOLDER_UNLOCK_CODE = "MOOSE-DEV-UNLOCK"

TrainingPlaceholderCheck = tokens.newToken(
    "TrainingPlaceholderCheck",
    check_id="",
    question="",
    code="",
    reveal="",
)

TrainingCSVCheck = tokens.newToken(
    "TrainingCSVCheck",
    check_id="",
    question="",
    expected_json="",
    absolute_tolerance=0.0,
    relative_tolerance=0.0,
    reveal="",
    next_page="",
    next_label="Continue to the next activity",
)

TrainingProgress = tokens.newToken(
    "TrainingProgress",
    progress_id="",
    title="",
    items_json="",
    style="",
    embedded=False,
)

TrainingSequence = tokens.newToken(
    "TrainingSequence",
    sequence_id="",
    title="",
    completion_id="",
    next_page="",
    next_label="Continue to the next exercise",
    legacy_first="",
)

TrainingSubstep = tokens.newToken(
    "TrainingSubstep",
    substep_id="",
    title="",
    requirements_json="",
)


def _setting_text(value):
    """Return a command setting without parser-preserved wrapper quotes."""
    if value is None:
        return None

    text = str(value).strip()
    if (
        len(text) >= 2
        and text[0] == text[-1]
        and text[0] in ("'", '"')
    ):
        return text[1:-1]
    return text


def make_extension(**kwargs):
    return TrainingExtension(**kwargs)


class TrainingExtension(command.CommandExtension):

    def extend(self, reader, renderer):
        self.requires(command)

        self.addCommand(reader, TrainingCheckCommand())
        self.addCommand(reader, TrainingPlaceholderCheckCommand())
        self.addCommand(reader, TrainingCSVCheckCommand())
        self.addCommand(reader, TrainingProgressCommand())
        self.addCommand(reader, TrainingSequenceCommand())
        self.addCommand(reader, TrainingSubstepCommand())

        renderer.add("TrainingCheck", RenderTrainingCheck())
        renderer.add("TrainingPlaceholderCheck", RenderTrainingPlaceholderCheck())
        renderer.add("TrainingCSVCheck", RenderTrainingCSVCheck())
        renderer.add("TrainingProgress", RenderTrainingProgress())
        renderer.add("TrainingSequence", RenderTrainingSequence())
        renderer.add("TrainingSubstep", RenderTrainingSubstep())

        if isinstance(renderer, renderers.MaterializeRenderer):
            renderer.addJavaScript(
                "heat-transfer-training-v5",
                "js/heat_transfer_training_v5.js",
            )


class TrainingCheckCommand(command.CommandComponent):
    COMMAND = "training"
    SUBCOMMAND = "check"

    @staticmethod
    def defaultSettings():
        settings = command.CommandComponent.defaultSettings()
        settings["id"] = (None, "Unique identifier used to save completion.")
        settings["question"] = (
            "Enter your answer.",
            "Prompt displayed above the answer field.",
        )
        settings["answer"] = (None, "Expected numerical answer.")
        settings["tolerance"] = (0.0, "Absolute numerical tolerance.")
        settings["reveal"] = (
            "",
            "Page revealed after the answer passes.",
        )
        return settings

    def createToken(self, parent, info, page, settings):
        required = ("id", "answer")
        missing = [name for name in required if settings[name] is None]
        if missing:
            raise common.exceptions.MooseDocsException(
                "Missing required training-check setting(s): {}".format(
                    ", ".join(missing)
                )
            )

        TrainingCheck(
            parent,
            check_id=_setting_text(settings["id"]),
            question=_setting_text(settings["question"]),
            answer=float(_setting_text(settings["answer"])),
            tolerance=float(_setting_text(settings["tolerance"])),
            reveal=_setting_text(settings["reveal"]) or "",
        )
        return parent


class TrainingPlaceholderCheckCommand(command.CommandComponent):
    """A navigation-only placeholder check.

    This accepts a shared unlock code instead of a validated numerical or
    CSV answer, so a guided sequence can be exercised end-to-end before the
    real gold value (which requires an actual MOOSE solve) is available.
    It intentionally looks different from the real check widgets so it is
    never mistaken for a validated physics check.
    """

    COMMAND = "training"
    SUBCOMMAND = "placeholder-check"

    @staticmethod
    def defaultSettings():
        settings = command.CommandComponent.defaultSettings()
        settings["id"] = (None, "Unique identifier used to save completion.")
        settings["question"] = (
            "This check is not yet implemented. Enter the development "
            "unlock code to continue.",
            "Prompt displayed above the code field.",
        )
        settings["code"] = (
            PLACEHOLDER_UNLOCK_CODE,
            "Shared unlock code accepted by this placeholder.",
        )
        settings["reveal"] = (
            "",
            "Page revealed after the code is accepted.",
        )
        return settings

    def createToken(self, parent, info, page, settings):
        required = ("id",)
        missing = [name for name in required if settings[name] is None]
        if missing:
            raise common.exceptions.MooseDocsException(
                "Missing required training-placeholder-check setting(s): {}".format(
                    ", ".join(missing)
                )
            )

        TrainingPlaceholderCheck(
            parent,
            check_id=_setting_text(settings["id"]),
            question=_setting_text(settings["question"]),
            code=_setting_text(settings["code"]),
            reveal=_setting_text(settings["reveal"]) or "",
        )
        return parent


class TrainingCSVCheckCommand(command.CommandComponent):
    COMMAND = "training"
    SUBCOMMAND = "csv-check"

    @staticmethod
    def defaultSettings():
        settings = command.CommandComponent.defaultSettings()
        settings["id"] = (None, "Unique identifier used to save completion.")
        settings["question"] = (
            "Select the CSV file generated by your completed MOOSE input.",
            "Prompt displayed above the file selector.",
        )
        settings["gold"] = (None, "Reference CSV file.")
        settings["columns"] = (
            None,
            "Optional space-separated list of columns to compare. By default, "
            "all columns except time are compared.",
        )
        settings["absolute_tolerance"] = (
            0.0,
            "Absolute numerical tolerance.",
        )
        settings["relative_tolerance"] = (
            1e-8,
            "Relative numerical tolerance.",
        )
        settings["reveal"] = (
            "",
            "Page revealed after the CSV passes.",
        )
        settings["next"] = (
            None,
            "Next exercise page revealed after the CSV passes.",
        )
        settings["next_label"] = (
            "Continue to the next activity",
            "Text displayed for the continuation link.",
        )
        return settings

    def createToken(self, parent, info, page, settings):
        required = ("id", "gold")
        missing = [name for name in required if settings[name] is None]
        if missing:
            raise common.exceptions.MooseDocsException(
                "Missing required CSV-check setting(s): {}".format(
                    ", ".join(missing)
                )
            )

        gold = _setting_text(settings["gold"])
        if not os.path.isabs(gold):
            gold = os.path.join(MooseDocs.ROOT_DIR, gold)

        if not os.path.isfile(gold):
            raise common.exceptions.MooseDocsException(
                "The CSV-check gold file does not exist: {}".format(gold)
            )

        try:
            with open(gold, "r", encoding="utf-8-sig", newline="") as stream:
                reader = csv.DictReader(stream)
                rows = list(reader)
        except (OSError, csv.Error) as error:
            raise common.exceptions.MooseDocsException(
                "Unable to read the CSV-check gold file '{}': {}".format(
                    gold, error
                )
            )

        if not rows or reader.fieldnames is None:
            raise common.exceptions.MooseDocsException(
                "The CSV-check gold file has no data rows: {}".format(gold)
            )

        columns_setting = _setting_text(settings["columns"])
        if columns_setting:
            columns = columns_setting.split()
        else:
            columns = [
                name
                for name in reader.fieldnames
                if name and name.strip().lower() != "time"
            ]

        final_row = rows[-1]
        expected = {}
        for name in columns:
            if name not in final_row:
                raise common.exceptions.MooseDocsException(
                    "Column '{}' is missing from the CSV-check gold file: {}".format(
                        name, gold
                    )
                )
            try:
                expected[name] = float(final_row[name])
            except (TypeError, ValueError):
                raise common.exceptions.MooseDocsException(
                    "The final value in column '{}' is not numeric in: {}".format(
                        name, gold
                    )
                )

        expected_json = base64.b64encode(
            json.dumps(expected, separators=(",", ":")).encode("utf-8")
        ).decode("ascii")

        TrainingCSVCheck(
            parent,
            check_id=_setting_text(settings["id"]),
            question=_setting_text(settings["question"]),
            expected_json=expected_json,
            absolute_tolerance=float(
                _setting_text(settings["absolute_tolerance"])
            ),
            relative_tolerance=float(
                _setting_text(settings["relative_tolerance"])
            ),
            reveal=_setting_text(settings["reveal"]) or "",
            next_page=_setting_text(settings["next"]) or "",
            next_label=_setting_text(settings["next_label"]),
        )
        return parent


class TrainingProgressCommand(command.CommandComponent):
    COMMAND = "training"
    SUBCOMMAND = "progress"

    @staticmethod
    def defaultSettings():
        settings = command.CommandComponent.defaultSettings()
        settings["id"] = (None, "Unique identifier for the progress widget.")
        settings["title"] = ("Training progress", "Progress-widget title.")
        settings["items"] = (
            None,
            "Space-separated training check identifiers in this track.",
        )
        settings["style"] = (
            "",
            "Optional inline CSS applied to the widget's own card element "
            "(e.g. to match heights across two widgets shown side by side). "
            "Ignored when embedded=true, since there is no card element in "
            "that case.",
        )
        settings["embedded"] = (
            "false",
            "When 'true', renders just the progress bar, status text, and "
            "reset button -- no wrapping card-panel, no title -- so this "
            "widget can be placed inside an existing card-panel (for "
            "example, directly below a module's own description) instead "
            "of appearing as its own separate, titled card.",
        )
        return settings

    def createToken(self, parent, info, page, settings):
        required = ("id", "items")
        missing = [name for name in required if settings[name] is None]
        if missing:
            raise common.exceptions.MooseDocsException(
                "Missing required training-progress setting(s): {}".format(
                    ", ".join(missing)
                )
            )

        items = _setting_text(settings["items"]).split()
        if not items:
            raise common.exceptions.MooseDocsException(
                "The training-progress items setting must contain at least one id."
            )

        items_json = base64.b64encode(
            json.dumps(items, separators=(",", ":")).encode("utf-8")
        ).decode("ascii")

        embedded = _setting_text(settings["embedded"]).strip().lower() == "true"

        TrainingProgress(
            parent,
            progress_id=_setting_text(settings["id"]),
            title=_setting_text(settings["title"]),
            items_json=items_json,
            style=_setting_text(settings["style"]) or "",
            embedded=embedded,
        )
        return parent


class TrainingSequenceCommand(command.CommandComponent):
    COMMAND = "training"
    SUBCOMMAND = "sequence"

    @staticmethod
    def defaultSettings():
        settings = command.CommandComponent.defaultSettings()
        settings["id"] = (None, "Unique identifier for the guided sequence.")
        settings["title"] = ("Guided exercise", "Sequence title.")
        settings["completion"] = (
            None,
            "Completion identifier recorded after the final substep.",
        )
        settings["next"] = ("", "Optional next exercise page.")
        settings["next_label"] = (
            "Continue to the next exercise",
            "Text displayed for the next-exercise link.",
        )
        settings["legacy_first"] = (
            "",
            "Optional earlier completion identifier migrated to Substep 1.",
        )
        return settings

    def createToken(self, parent, info, page, settings):
        required = ("id", "completion")
        missing = [name for name in required if settings[name] is None]
        if missing:
            raise common.exceptions.MooseDocsException(
                "Missing required training-sequence setting(s): {}".format(
                    ", ".join(missing)
                )
            )

        TrainingSequence(
            parent,
            sequence_id=_setting_text(settings["id"]),
            title=_setting_text(settings["title"]),
            completion_id=_setting_text(settings["completion"]),
            next_page=_setting_text(settings["next"]) or "",
            next_label=_setting_text(settings["next_label"]),
            legacy_first=_setting_text(settings["legacy_first"]) or "",
        )
        return parent


class TrainingSubstepCommand(command.CommandComponent):
    COMMAND = "training"
    SUBCOMMAND = "substep"

    @staticmethod
    def defaultSettings():
        settings = command.CommandComponent.defaultSettings()
        settings["id"] = (None, "Unique identifier for this substep.")
        settings["title"] = (None, "Title displayed in the stepper navigation.")
        settings["requires"] = (
            None,
            "Space-separated check identifiers required to finish the substep.",
        )
        return settings

    def createToken(self, parent, info, page, settings):
        required = ("id", "title", "requires")
        missing = [name for name in required if settings[name] is None]
        if missing:
            raise common.exceptions.MooseDocsException(
                "Missing required training-substep setting(s): {}".format(
                    ", ".join(missing)
                )
            )

        requirements = _setting_text(settings["requires"]).split()
        if not requirements:
            raise common.exceptions.MooseDocsException(
                "A training substep must require at least one check identifier."
            )

        requirements_json = base64.b64encode(
            json.dumps(requirements, separators=(",", ":")).encode("utf-8")
        ).decode("ascii")

        if "block" not in info or not info["block"].strip():
            raise common.exceptions.MooseDocsException(
                "The training substep command must use block syntax and "
                "contain the complete substep content."
            )

        substep = TrainingSubstep(
            parent,
            substep_id=_setting_text(settings["id"]),
            title=_setting_text(settings["title"]),
            requirements_json=requirements_json,
        )
        return substep


class RenderTrainingCheck(components.RenderComponent):

    def createHTML(self, parent, token, page):
        wrapper = html.Tag(
            parent,
            "div",
            **{
                "data-check-id": token["check_id"],
                "data-answer": str(token["answer"]),
                "data-tolerance": str(token["tolerance"]),
            }
        )
        wrapper.addClass("moose-training-check")

        html.Tag(wrapper, "p", string=token["question"])

        answer = html.Tag(
            wrapper,
            "input",
            type="text",
            placeholder="A number, or MOOSE-DEV-UNLOCK",
            **{"aria-label": token["question"]},
        )
        answer.addClass("moose-training-answer")

        button = html.Tag(
            wrapper,
            "button",
            type="button",
            string="Check answer",
        )
        button.addClass("btn")
        button.addClass("moose-training-submit")

        feedback = html.Tag(
            wrapper,
            "p",
            **{"aria-live": "polite"},
        )
        feedback.addClass("moose-training-feedback")

        if token["reveal"]:
            reveal = html.Tag(
                wrapper,
                "a",
                href=token["reveal"],
                string="Open hints and solution",
                style="display:none;",
            )
            reveal.addClass("btn")
            reveal.addClass("moose-training-reveal")

        return parent


class RenderTrainingPlaceholderCheck(components.RenderComponent):

    def createHTML(self, parent, token, page):
        wrapper = html.Tag(
            parent,
            "div",
            **{
                "data-check-id": token["check_id"],
                "data-code": token["code"],
                "style": "border-left: 4px solid #ef6c00;",
            }
        )
        wrapper.addClass("moose-training-placeholder-check")
        wrapper.addClass("card-panel")

        banner = html.Tag(
            wrapper,
            "p",
            string=(
                "\u26a0 Placeholder check \u2014 accepts a shared "
                "development unlock code only. This is not a validated "
                "physics check."
            ),
            style="color:#ef6c00; font-weight:600; margin-top:0;",
        )
        banner.addClass("moose-training-placeholder-banner")

        html.Tag(wrapper, "p", string=token["question"])

        answer = html.Tag(
            wrapper,
            "input",
            type="text",
            **{"aria-label": token["question"]},
        )
        answer.addClass("moose-training-placeholder-answer")

        button = html.Tag(
            wrapper,
            "button",
            type="button",
            string="Check code",
        )
        button.addClass("btn")
        button.addClass("moose-training-placeholder-submit")

        feedback = html.Tag(
            wrapper,
            "p",
            **{"aria-live": "polite"},
        )
        feedback.addClass("moose-training-placeholder-feedback")

        if token["reveal"]:
            reveal = html.Tag(
                wrapper,
                "a",
                href=token["reveal"],
                string="Open hints and solution",
                style="display:none;",
            )
            reveal.addClass("btn")
            reveal.addClass("moose-training-placeholder-reveal")

        return parent


class RenderTrainingCSVCheck(components.RenderComponent):

    def createHTML(self, parent, token, page):
        wrapper = html.Tag(
            parent,
            "div",
            **{
                "data-check-id": token["check_id"],
                "data-expected": token["expected_json"],
                "data-absolute-tolerance": str(token["absolute_tolerance"]),
                "data-relative-tolerance": str(token["relative_tolerance"]),
            }
        )
        wrapper.addClass("moose-training-csv-check")

        html.Tag(wrapper, "p", string=token["question"])

        upload = html.Tag(
            wrapper,
            "input",
            type="file",
            accept=".csv,text/csv",
            **{"aria-label": token["question"]},
        )
        upload.addClass("moose-training-csv-file")

        html.Tag(
            wrapper,
            "p",
            string=(
                "Or, enter the shared development unlock code instead of "
                "a file:"
            ),
            style="margin-bottom:0.25rem;color:#666;font-size:0.9em;",
        )

        code_input = html.Tag(
            wrapper,
            "input",
            type="text",
            placeholder="MOOSE-DEV-UNLOCK",
            **{"aria-label": "Development unlock code"},
        )
        code_input.addClass("moose-training-csv-code")

        button = html.Tag(
            wrapper,
            "button",
            type="button",
            string="Check CSV output",
        )
        button.addClass("btn")
        button.addClass("moose-training-csv-submit")

        feedback = html.Tag(
            wrapper,
            "p",
            **{"aria-live": "polite"},
        )
        feedback.addClass("moose-training-csv-feedback")

        results = html.Tag(wrapper, "div")
        results.addClass("moose-training-csv-results")

        if token["reveal"]:
            reveal = html.Tag(
                wrapper,
                "a",
                href=token["reveal"],
                string="Open hints and solution",
                style="display:none;",
            )
            reveal.addClass("btn")
            reveal.addClass("moose-training-csv-reveal")

        if token["next_page"]:
            next_link = html.Tag(
                wrapper,
                "a",
                href=token["next_page"],
                string=token["next_label"],
                style="display:none; margin-left:0.5rem;",
            )
            next_link.addClass("btn")
            next_link.addClass("moose-training-csv-next")

        return parent


class RenderTrainingProgress(components.RenderComponent):

    def createHTML(self, parent, token, page):
        wrapper_kwargs = {
            "data-progress-id": token["progress_id"],
            "data-items": token["items_json"],
        }
        if token["style"]:
            wrapper_kwargs["style"] = token["style"]
        wrapper = html.Tag(
            parent,
            "div",
            **wrapper_kwargs
        )
        wrapper.addClass("moose-training-progress")
        if not token["embedded"]:
            wrapper.addClass("card-panel")
            html.Tag(wrapper, "h3", string=token["title"])

        meter = html.Tag(
            wrapper,
            "div",
            **{
                "role": "progressbar",
                "aria-valuemin": "0",
                "aria-valuemax": "100",
                "aria-valuenow": "0",
                "aria-label": token["title"],
            }
        )
        meter.addClass("progress")
        meter.addClass("moose-training-progress-meter")

        bar = html.Tag(meter, "div", style="width:0%;")
        bar.addClass("determinate")
        bar.addClass("moose-training-progress-bar")

        status = html.Tag(
            wrapper,
            "p",
            string="Progress is loading.",
            **{"aria-live": "polite"},
        )
        status.addClass("moose-training-progress-status")

        reset = html.Tag(
            wrapper,
            "button",
            type="button",
            string="Reset this track",
            style="display:none;",
        )
        reset.addClass("btn-flat")
        reset.addClass("moose-training-progress-reset")

        return parent


class RenderTrainingSequence(components.RenderComponent):

    def createHTML(self, parent, token, page):
        wrapper = html.Tag(
            parent,
            "div",
            **{
                "data-sequence-id": token["sequence_id"],
                "data-title": token["title"],
                "data-completion-id": token["completion_id"],
                "data-next-page": token["next_page"],
                "data-next-label": token["next_label"],
                "data-legacy-first": token["legacy_first"],
            }
        )
        wrapper.addClass("card-panel")
        wrapper.addClass("moose-training-sequence")
        html.Tag(wrapper, "p", string="Loading the guided exercise…")
        return parent


class RenderTrainingSubstep(components.RenderComponent):

    def createHTML(self, parent, token, page):
        panel = html.Tag(
            parent,
            "div",
            **{
                "data-substep-id": token["substep_id"],
                "data-title": token["title"],
                "data-requirements": token["requirements_json"],
                "style": "display:none;",
            }
        )
        panel.addClass("moose-training-substep-panel")
        return panel
