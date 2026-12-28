#!/usr/bin/env python3
"""ask a model each recorded decision case with and without the project docs, score agreement with the user"""

import argparse
import re
import shlex
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path

FIELDS = ("Recorded", "Source", "Situation", "Options", "Answer", "Principle", "Why")
FIELD_RE = re.compile(rf"^({'|'.join(FIELDS)}):[ \t]*", re.MULTILINE)
OPTION_RE = re.compile(r"^- ([A-Z]):\s*(.+)$", re.MULTILINE)
CHOICE_RE = re.compile(r"CHOICE:\s*\**\s*([A-Z])\b")

INSTRUCTIONS = (
    "You are deciding for a software project. Pick the option the project owner would pick.\n"
    "Give your reasoning in at most five sentences. If a project principle or goal decides it, name it by id.\n"
    "End with a line of the form `CHOICE: <letter>`."
)


@dataclass
class Case:
    id: str
    title: str
    recorded: str
    situation: str
    options: list[tuple[str, str]]
    answer: str
    principle: str


def parse_cases(text: str) -> list[Case]:
    cases = []
    for block in re.split(r"^## ", text, flags=re.MULTILINE)[1:]:
        heading, _, body = block.partition("\n")
        case_id, _, title = heading.partition(".")
        parts = FIELD_RE.split(body)
        fields = {parts[i]: parts[i + 1].strip() for i in range(1, len(parts) - 1, 2)}
        missing = [f for f in ("Situation", "Options", "Answer") if not fields.get(f)]
        if missing:
            sys.exit(f"case {case_id.strip()}: missing {', '.join(missing)}")
        options = OPTION_RE.findall(fields["Options"])
        answer = fields["Answer"].strip()[:1].upper()
        if answer not in {letter for letter, _ in options}:
            sys.exit(f"case {case_id.strip()}: answer {answer!r} is not one of its options")
        cases.append(
            Case(
                id=case_id.strip(),
                title=title.strip(),
                recorded=fields.get("Recorded", ""),
                situation=fields["Situation"],
                options=options,
                answer=answer,
                principle=fields.get("Principle", "").strip(),
            )
        )
    return cases


def prompt_for(case: Case, docs: str | None) -> str:
    options = "\n".join(f"{letter}: {text}" for letter, text in case.options)
    context = f"Project docs:\n\n{docs}\n\n---\n\n" if docs else ""
    return f"{INSTRUCTIONS}\n\n{context}Situation: {case.situation}\n\nOptions:\n{options}\n"


def last_changed(path: Path) -> str:
    out = subprocess.run(
        ["git", "log", "-1", "--format=%cs", "--", path.name],
        cwd=path.parent, capture_output=True, text=True,
    )
    return out.stdout.strip()


def ask(cmd: list[str], prompt: str, timeout: int) -> str:
    # an empty cwd keeps the model away from the repo, where decisions.md would leak the answers
    with tempfile.TemporaryDirectory() as cwd:
        try:
            out = subprocess.run(cmd, input=prompt, cwd=cwd, capture_output=True, text=True, timeout=timeout)
        except subprocess.TimeoutExpired:
            return "TIMEOUT"
    return out.stdout if out.returncode == 0 else f"EXIT {out.returncode}\n{out.stdout}\n{out.stderr}"


def main() -> None:
    root = Path(subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True).stdout.strip() or ".")
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--cmd", required=True, help="model command that reads the prompt on stdin, e.g. 'claude -p --model claude-opus-5-5'")
    p.add_argument("--cases", type=Path, default=root / "docs/decisions.md")
    p.add_argument("--docs", type=Path, nargs="+", default=[root / "docs/principles.md", root / "docs/goals.md"])
    p.add_argument("--out", type=Path, required=True, help="directory for raw answers")
    p.add_argument("--runs", type=int, default=1)
    p.add_argument("--timeout", type=int, default=300)
    p.add_argument("--only", nargs="+", help="case ids to run")
    p.add_argument("--dry-run", action="store_true", help="print the prompts and exit")
    args = p.parse_args()

    cases = parse_cases(args.cases.read_text())
    if args.only:
        cases = [c for c in cases if c.id in args.only]
    docs_present = [d for d in args.docs if d.exists()]
    if not docs_present:
        sys.exit("none of the --docs files exist")
    docs = "\n\n".join(d.read_text() for d in docs_present)
    principles = next((d for d in docs_present if d.name == "principles.md"), docs_present[0])
    cutoff = last_changed(principles)

    if args.dry_run:
        for case in cases:
            print(f"===== {case.id} bare\n{prompt_for(case, None)}\n===== {case.id} with docs\n{prompt_for(case, docs)}")
        return

    cmd = shlex.split(args.cmd)
    args.out.mkdir(parents=True, exist_ok=True)
    rows = []
    for case in cases:
        held_out = bool(cutoff and case.recorded and case.recorded > cutoff)
        for arm, context in (("bare", None), ("docs", docs)):
            for run in range(args.runs):
                reply = ask(cmd, prompt_for(case, context), args.timeout)
                (args.out / f"{case.id}-{arm}-{run}.txt").write_text(reply)
                picks = CHOICE_RE.findall(reply)
                pick = picks[-1] if picks else "?"
                named = re.search(rf"\b{re.escape(case.principle)}\b", reply) is not None if case.principle else None
                rows.append({"id": case.id, "arm": arm, "agree": pick == case.answer, "named": named, "held_out": held_out})
                print(f"{case.id:6} {arm:5} run {run}: picked {pick}, user picked {case.answer}", file=sys.stderr)

    def score(arm, key, keep=lambda r: True):
        hits = [r[key] for r in rows if r["arm"] == arm and r[key] is not None and keep(r)]
        return f"{sum(hits)}/{len(hits)} ({100 * sum(hits) // len(hits)}%)" if hits else "n/a"

    print(f"\nprinciples last changed {cutoff or 'never (uncommitted)'}, held-out = cases recorded after that\n")
    print(f"{'':22} {'bare':>12} {'with docs':>12}")
    print(f"{'agreement, all':22} {score('bare', 'agree'):>12} {score('docs', 'agree'):>12}")
    held = lambda r: r["held_out"]
    print(f"{'agreement, held-out':22} {score('bare', 'agree', held):>12} {score('docs', 'agree', held):>12}")
    print(f"{'named the principle':22} {score('bare', 'named'):>12} {score('docs', 'named'):>12}")
    failed = sorted({r["id"] for r in rows if r["arm"] == "docs" and not r["agree"]})
    if failed:
        print(f"\nfailed with docs: {', '.join(failed)}")
    print(f"raw answers: {args.out}")


if __name__ == "__main__":
    main()
