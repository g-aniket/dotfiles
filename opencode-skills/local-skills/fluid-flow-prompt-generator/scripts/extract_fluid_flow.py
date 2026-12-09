#!/usr/bin/env python3
"""Stage the input for generating a Fluid Flow prompt for one LEAP page.

Takes the full application.xml, keeps only the parts the Fluid Flow base prompt
needs for the chosen form/page, and writes <base prompt> + <extracted XML> to a
staging file. An LLM then executes that file to produce the runtime prompt, and
finalize_output.py saves the result. The base prompt text is never modified,
apart from filling the ##_PageId_## placeholder (and optional channel ones).

Usage:
    python extract_fluid_flow.py --list --xml application.xml
    python extract_fluid_flow.py --xml application.xml --app-id <id> \
        --form-id <form> --page-id <page>
"""
import argparse
import copy
import re
import sys
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

SKILL_DIR = Path(__file__).resolve().parent.parent
DEFAULT_BASE_PROMPT = SKILL_DIR / "base_prompt.md"
PLACEHOLDER_MARK = "PASTE_FLUID_FLOW_BASE_PROMPT_HERE"

# Application-level sections that never influence a page's chatbot flow.
DROPPED_SECTIONS = {
    "dependencies", "files", "customTheme", "security", "serviceDescriptions",
    "rules", "compose", "compile",
}
# Presentation-only attributes; dropped when empty to keep the prompt lean.
NOISE_ATTRS = {
    "customCssClasses", "customAttribute", "dataLabel", "serviceOnLoadId",
    "serviceOnNewId", "origUid",
}


class ExtractError(Exception):
    """Raised for user-fixable problems (bad IDs, missing files)."""


# ---------------------------------------------------------------- parsing ---

def load_application(xml_path):
    """Parse the XML file and return its <application> element."""
    try:
        tree = ET.parse(xml_path)
    except (ET.ParseError, OSError) as exc:
        raise ExtractError(f"Cannot read XML '{xml_path}': {exc}")
    app = next((e for e in tree.getroot().iter() if e.tag == "application"), None)
    if app is None:
        raise ExtractError("No <application> element found in the XML.")
    return app


def norm_id(value):
    """Normalise IDs so '4f96-..' and '_4f96_..' compare equal."""
    return re.sub(r"[-_]", "", (value or "").lower())


def check_app_id(app, app_id):
    """Fail early when the supplied app ID does not belong to this XML."""
    known = [app.get(k) for k in ("uid", "name", "publishedName", "baseUid")]
    if norm_id(app_id) not in {norm_id(k) for k in known if k}:
        raise ExtractError(
            f"App ID '{app_id}' does not match this XML. Known IDs: "
            + ", ".join(dict.fromkeys(k for k in known if k)))


def find_by_name_or_uid(parent, tag, ident, what):
    """Return the child <tag> whose name or uid equals ident."""
    for el in parent.iter(tag):
        if ident in (el.get("name"), el.get("uid")):
            return el
    raise ExtractError(f"{what} '{ident}' not found.")


def print_inventory(app):
    """Print every form and page so the user can pick valid IDs."""
    print(f"Application: {app.get('name')}  (uid {app.get('uid')})\n")
    print(f"{'FORM':<28}{'PAGE':<24}FORM UID")
    for form in app.find("ui"):
        for page in form.find("pages"):
            print(f"{form.get('name'):<28}{page.get('name'):<24}{form.get('uid')}")


# ------------------------------------------------------------- extraction ---

def nested_form_names(element):
    """Forms embedded in a page: table inner forms and aggregation bound types."""
    names = {t.get("form") for t in element.iter("table") if t.get("form")}
    names |= {a.get("boundType") for a in element.iter("aggregation") if a.get("boundType")}
    return names


def collect_forms(ui, main_form, page):
    """Return main form (pruned to the chosen page) plus nested forms, in order."""
    pruned = copy.deepcopy(main_form)
    pages = pruned.find("pages")
    for p in list(pages):
        if p.get("name") != page.get("name") or p.get("uid") != page.get("uid"):
            pages.remove(p)

    forms, seen, queue = [pruned], {main_form.get("name")}, [pruned]
    by_name = {f.get("name"): f for f in ui}
    while queue:  # nested forms can themselves embed further forms
        for name in sorted(nested_form_names(queue.pop(0)) - seen):
            if name in by_name:
                seen.add(name)
                nested = copy.deepcopy(by_name[name])
                forms.append(nested)
                queue.append(nested)
    return forms


def service_ids_used(forms):
    """Service-mapping UIDs referenced by events anywhere in the kept forms."""
    return {e.get("serviceId") for f in forms for e in f.iter("event") if e.get("serviceId")}


def select_children(section, keep):
    """Copy a section keeping only children for which keep(child) is True."""
    out = ET.Element(section.tag, section.attrib)
    out.extend(copy.deepcopy(c) for c in section if keep(c))
    return out


def build_minimal_application(app, form_id, page_id):
    """Assemble the reduced <application> for the chosen form/page."""
    main_form = find_by_name_or_uid(app.find("ui"), "form", form_id, "Form")
    page = find_by_name_or_uid(main_form.find("pages"), "page", page_id,
                               f"Page (in form '{main_form.get('name')}')")
    forms = collect_forms(app.find("ui"), main_form, page)
    form_names = {f.get("name") for f in forms}
    used_services = service_ids_used(forms)

    out = ET.Element("application", {k: v for k, v in app.attrib.items()
                                      if k in ("uid", "name", "lang", "version")})
    for tag in ("description", "label"):
        if app.find(tag) is not None:
            out.append(copy.deepcopy(app.find(tag)))

    out.append(select_children(app.find("bindings"), lambda b: b.get("form") in form_names))

    # App-level start-up code is only relevant if the page relies on shared helpers.
    page_js = "".join("".join(e.itertext()) for e in page.iter("event"))
    if app.find("events") is not None and "getSharedData" in page_js:
        out.append(copy.deepcopy(app.find("events")))

    out.append(select_children(app.find("services"), lambda s: s.get("name") == main_form.get("name")))
    out.append(select_children(app.find("types"), lambda t: t.get("name") in form_names))

    ui = ET.SubElement(out, "ui")
    ui.extend(forms)

    out.append(select_children(
        app.find("serviceMappings"),
        lambda m: m.get("uid") in used_services or m.get("formUid") == main_form.get("uid")))
    return out, main_form, page


def tidy(element, pretty):
    """Drop empty noise attributes and whitespace-only text; optionally indent."""
    for el in element.iter():
        for attr in NOISE_ATTRS:
            if el.get(attr) == "":
                del el.attrib[attr]
        if len(el):  # container: whitespace between children is meaningless
            el.text = el.text if (el.text and el.text.strip()) else None
        if el.tail is not None and not el.tail.strip():
            el.tail = None
    if pretty and hasattr(ET, "indent"):
        ET.indent(element, space=" ")


# ----------------------------------------------------------------- output ---

def build_prompt(base_path, page_name, xml_text, channel, channel_instructions):
    """Fill placeholders in the untouched base prompt and attach the XML."""
    base = Path(base_path).read_text(encoding="utf-8")
    if PLACEHOLDER_MARK in base or not base.strip():
        raise ExtractError(f"Paste your Fluid Flow base prompt into '{base_path}' first.")
    if "##_PageId_##" not in base:
        print("Warning: base prompt has no ##_PageId_## placeholder.", file=sys.stderr)
    base = base.replace("##_PageId_##", page_name)
    if channel:
        base = base.replace("##_Channel_##", channel)
    if channel_instructions:
        base = base.replace("##_ChannelCustomInstructions_##", channel_instructions)
    return (f"{base.rstrip()}\n\n---\n\n## APPLICATION XML\n\n"
            f"===APPLICATION_XML_START===\n{xml_text}\n===APPLICATION_XML_END===\n")


def parse_args():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--xml", required=True, help="Path to the full application.xml")
    ap.add_argument("--list", action="store_true", help="List forms/pages and exit")
    ap.add_argument("--app-id", help="Application uid or name")
    ap.add_argument("--form-id", help="Form name or uid (e.g. F_SalesOrders)")
    ap.add_argument("--page-id", help="Page name or uid (e.g. P_SalesOrders)")
    ap.add_argument("--stage-dir", help="Where to write the staging files (default: system temp)")
    ap.add_argument("--base-prompt", default=str(DEFAULT_BASE_PROMPT),
                    help="Base prompt file (default: skill's base_prompt.md)")
    ap.add_argument("--channel", help="Optional: fills ##_Channel_##")
    ap.add_argument("--channel-instructions", help="Optional: fills ##_ChannelCustomInstructions_##")
    ap.add_argument("--pretty", action="store_true", help="Indent the extracted XML")
    args = ap.parse_args()
    if not args.list and not all((args.app_id, args.form_id, args.page_id)):
        ap.error("--app-id, --form-id and --page-id are required (or use --list)")
    return args


def main():
    args = parse_args()
    try:
        app = load_application(args.xml)
        if args.list:
            print_inventory(app)
            return 0
        check_app_id(app, args.app_id)
        minimal, form, page = build_minimal_application(app, args.form_id, args.page_id)
        tidy(minimal, args.pretty)
        xml_text = ET.tostring(minimal, encoding="unicode")
        prompt = build_prompt(args.base_prompt, page.get("name"), xml_text,
                              args.channel, args.channel_instructions)
    except ExtractError as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1

    stage_dir = Path(args.stage_dir) if args.stage_dir else Path(tempfile.gettempdir()) / "fluid-flow"
    stage_dir.mkdir(parents=True, exist_ok=True)
    stem = f"{form.get('name')}_{page.get('name')}"
    input_file = stage_dir / f"{stem}_input.md"
    input_file.write_text(prompt, encoding="utf-8")

    full_kb = Path(args.xml).stat().st_size / 1024
    print(f"Form: {form.get('name')} | Page: {page.get('name')}")
    print(f"XML reduced: {full_kb:,.0f} KB -> {len(xml_text) / 1024:,.1f} KB")
    print(f"INPUT_FILE: {input_file}")
    print(f"DRAFT_FILE: {stage_dir / (stem + '_draft.md')}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
