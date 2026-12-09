#!/usr/bin/env python3
"""Split a generated Fluid Flow response into its final output files.

The base prompt makes the model end its response with a tool-schema array
wrapped in ===TOOL_CALLS_JSON_START=== / ===TOOL_CALLS_JSON_END=== markers.
This script saves the prompt text and the tool JSON as two files:

    <out-dir>/<Form>_<Page>_FluidFlowPrompt.md
    <out-dir>/<Form>_<Page>_ToolCalls.json

Usage:
    python finalize_output.py --draft <stage>/<Form>_<Page>_draft.md --out-dir <dir>
"""
import argparse
import json
import re
import sys
from pathlib import Path

START_MARK = "===TOOL_CALLS_JSON_START==="
END_MARK = "===TOOL_CALLS_JSON_END==="


class FinalizeError(Exception):
    """Raised for problems the caller can fix by regenerating the draft."""


def split_draft(text):
    """Return (prompt_text, tools_list) from the raw model response."""
    if START_MARK not in text or END_MARK not in text:
        raise FinalizeError(f"Draft is missing the {START_MARK} / {END_MARK} markers.")
    prompt, rest = text.split(START_MARK, 1)
    raw_json = rest.split(END_MARK, 1)[0]
    # Models sometimes wrap the array in a markdown fence despite instructions.
    raw_json = re.sub(r"^\s*```(?:json)?\s*|\s*```\s*$", "", raw_json)
    try:
        tools = json.loads(raw_json)
    except json.JSONDecodeError as exc:
        raise FinalizeError(f"Tool-calls block is not valid JSON: {exc}")
    if not isinstance(tools, list) or not tools:
        raise FinalizeError("Tool-calls block must be a non-empty JSON array.")
    return prompt.strip(), tools


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--draft", required=True, help="Draft file holding the generated response")
    ap.add_argument("--out-dir", required=True, help="Directory for the final files")
    args = ap.parse_args()

    draft = Path(args.draft)
    if not draft.is_file():
        print(f"ERROR: draft file not found: {draft}", file=sys.stderr)
        return 1
    try:
        prompt, tools = split_draft(draft.read_text(encoding="utf-8"))
    except FinalizeError as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1

    stem = re.sub(r"_draft$", "", draft.stem)
    out_dir = Path(args.out_dir).expanduser()
    out_dir.mkdir(parents=True, exist_ok=True)
    prompt_file = out_dir / f"{stem}_FluidFlowPrompt.md"
    tools_file = out_dir / f"{stem}_ToolCalls.json"
    prompt_file.write_text(prompt + "\n", encoding="utf-8")
    tools_file.write_text(json.dumps(tools, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    names = [t.get("function", {}).get("name", "?") for t in tools]
    print(f"Prompt written: {prompt_file}  ({len(prompt) / 1024:,.1f} KB)")
    print(f"Tool calls written: {tools_file}  ({len(tools)} tools: {', '.join(names)})")
    # The base prompt forbids backticks because the prompt is stored in a LEAP field.
    if "`" in prompt:
        print("WARNING: the prompt contains backtick characters; regenerate or remove them.",
              file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
