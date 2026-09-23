import base64
import csv
import json
import os

import MooseDocs

from .. import common
from ..base import components, renderers
from ..tree import tokens, html
from . import command


def make_extension(**kwargs):
    return TrainingExtension(**kwargs)


TrainingCheck = tokens.newToken(
    "TrainingCheck",
    check_id="",
    question="",
    answer=0.0,
    tolerance=0.0,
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
)


class TrainingExtension(command.CommandExtension):

    def extend(self, reader, renderer):
        self.requires(command)

        self.addCommand(reader, TrainingCheckCommand())
        self.addCommand(reader, TrainingCSVCheckCommand())

        renderer.add("TrainingCheck", RenderTrainingCheck())
        renderer.add("TrainingCSVCheck", RenderTrainingCSVCheck())

    def postTokenize(self, page, ast):
        renderer = self.translator.renderer

        has_training = (
            common.has_tokens(ast, "TrainingCheck")
            or common.has_tokens(ast, "TrainingCSVCheck")
        )

        if has_training and isinstance(
            renderer, renderers.HTMLRenderer
        ):
            renderer.addJavaScript(
                "heat-transfer-training",
                "js/heat_transfer_training.js",
                page,
            )


class TrainingCheckCommand(command.CommandComponent):

    COMMAND = "training"
    SUBCOMMAND = "check"

    @staticmethod
    def defaultSettings():
        settings = command.CommandComponent.defaultSettings()

        settings["id"] = (
            None,
            "Unique identifier used to save completion status.",
        )
        settings["question"] = (
            "Enter the midpoint temperature T(x=0.05).",
            "Question displayed to the trainee.",
        )
        settings["answer"] = (
            None,
            "Expected numerical answer.",
        )
        settings["tolerance"] = (
            1e-6,
            "Absolute acceptance tolerance.",
        )
        settings["reveal"] = (
            None,
            "Page revealed after the correct answer.",
        )

        return settings

    def createToken(self, parent, info, page, settings):
        required = ("id", "answer", "reveal")
        missing = [
            name
            for name in required
            if settings[name] is None
        ]

        if missing:
            raise common.exceptions.MooseDocsException(
                "Missing required training-check setting(s): {}".format(
                    ", ".join(missing)
                )
            )

        TrainingCheck(
            parent,
            check_id=settings["id"],
            question=settings["question"],
            answer=float(settings["answer"]),
            tolerance=float(settings["tolerance"]),
            reveal=settings["reveal"],
        )

        return parent


class RenderTrainingCheck(components.RenderComponent):

    def createHTML(self, parent, token, page):
        return self._create(parent, token)

    def createMaterialize(self, parent, token, page):
        return self._create(parent, token)

    def _create(self, parent, token):
        wrapper = html.Tag(
            parent,
            "div",
            **{
                "data-check-id": token["check_id"],
                "data-answer": str(token["answer"]),
                "data-tolerance": str(token["tolerance"]),
            },
        )
        wrapper.addClass("moose-training-check")

        html.Tag(
            wrapper,
            "p",
            string=token["question"],
        )

        answer = html.Tag(
            wrapper,
            "input",
            type="number",
            step="any",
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


class TrainingCSVCheckCommand(command.CommandComponent):

    COMMAND = "training"
    SUBCOMMAND = "csv-check"

    @staticmethod
    def defaultSettings():
        settings = command.CommandComponent.defaultSettings()

        settings["id"] = (
            None,
            "Unique identifier used to save completion status.",
        )
        settings["question"] = (
            "Select the CSV file generated by your completed MOOSE input.",
            "Instructions displayed to the trainee.",
        )
        settings["gold"] = (
            None,
            "Gold CSV path relative to the MOOSE repository root.",
        )
        settings["columns"] = (
            "",
            "Space-separated columns to check. By default, all except time.",
        )
        settings["absolute_tolerance"] = (
            0.01,
            "Absolute numerical tolerance.",
        )
        settings["relative_tolerance"] = (
            1e-8,
            "Relative numerical tolerance.",
        )
        settings["reveal"] = (
            None,
            "Hints or solution page revealed after the CSV passes.",
        )
        settings["next"] = (
            None,
            "Next exercise page revealed after the CSV passes.",
        )

        return settings

    def createToken(self, parent, info, page, settings):
        required = ("id", "gold", "reveal")
        missing = [
            name
            for name in required
            if settings[name] is None
        ]

        if missing:
            raise common.exceptions.MooseDocsException(
                "Missing required CSV-check setting(s): {}".format(
                    ", ".join(missing)
                )
            )

        gold_path = settings["gold"]

        if not os.path.isabs(gold_path):
            gold_path = os.path.join(
                MooseDocs.ROOT_DIR,
                gold_path,
            )

        if not os.path.isfile(gold_path):
            raise common.exceptions.MooseDocsException(
                "Training gold CSV does not exist: {}".format(
                    gold_path
                )
            )

        with open(
            gold_path,
            newline="",
            encoding="utf-8-sig",
        ) as csv_file:
            rows = [
                row
                for row in csv.reader(csv_file)
                if any(value.strip() for value in row)
            ]

        if len(rows) < 2:
            raise common.exceptions.MooseDocsException(
                "Training gold CSV must contain a header and data: {}".format(
                    gold_path
                )
            )

        header = [
            value.strip()
            for value in rows[0]
        ]
        final_row = [
            value.strip()
            for value in rows[-1]
        ]

        if len(header) != len(final_row):
            raise common.exceptions.MooseDocsException(
                "Header and final row have different column counts in: "
                "{}".format(gold_path)
            )

        requested_columns = str(
            settings["columns"]
        ).split()

        if not requested_columns:
            requested_columns = [
                name
                for name in header
                if name.lower() not in ("time", "timestep")
            ]

        missing_columns = [
            name
            for name in requested_columns
            if name not in header
        ]

        if missing_columns:
            raise common.exceptions.MooseDocsException(
                "Gold CSV is missing requested column(s): {}".format(
                    ", ".join(missing_columns)
                )
            )

        expected = {}

        for name in requested_columns:
            index = header.index(name)

            try:
                expected[name] = float(final_row[index])
            except ValueError as error:
                raise common.exceptions.MooseDocsException(
                    "Final value for CSV column '{}' is not numeric.".format(
                        name
                    )
                ) from error

        expected_json = json.dumps(
            expected,
            separators=(",", ":"),
        )
        expected_base64 = base64.b64encode(
            expected_json.encode("utf-8")
        ).decode("ascii")

        TrainingCSVCheck(
            parent,
            check_id=settings["id"],
            question=settings["question"],
            expected_json=expected_base64,
            absolute_tolerance=float(
                settings["absolute_tolerance"]
            ),
            relative_tolerance=float(
                settings["relative_tolerance"]
            ),
            reveal=settings["reveal"],
            next_page=settings["next"] or "",
        )

        return parent


class RenderTrainingCSVCheck(components.RenderComponent):

    def createHTML(self, parent, token, page):
        return self._create(parent, token)

    def createMaterialize(self, parent, token, page):
        return self._create(parent, token)

    def _create(self, parent, token):
        wrapper = html.Tag(
            parent,
            "div",
            **{
                "data-check-id": token["check_id"],
                "data-expected": token["expected_json"],
                "data-absolute-tolerance": str(
                    token["absolute_tolerance"]
                ),
                "data-relative-tolerance": str(
                    token["relative_tolerance"]
                ),
            },
        )
        wrapper.addClass("moose-training-csv-check")

        html.Tag(
            wrapper,
            "p",
            string=token["question"],
        )

        upload = html.Tag(
            wrapper,
            "input",
            type="file",
            accept=".csv,text/csv",
            **{"aria-label": token["question"]},
        )
        upload.addClass("moose-training-csv-file")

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

        results = html.Tag(
            wrapper,
            "div",
        )
        results.addClass("moose-training-csv-results")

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
                string="Continue to next exercise",
                style="display:none; margin-left:0.5rem;",
            )
            next_link.addClass("btn")
            next_link.addClass("moose-training-csv-next")

        return parent
