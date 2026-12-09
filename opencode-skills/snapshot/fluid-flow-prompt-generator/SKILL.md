---
name: fluid-flow-prompt-generator
description: Generate the Fluid Flow runtime prompt for one page of a LEAP application. Use whenever the user wants to create, build or regenerate a fluid flow prompt, or give an application.xml with a form and page. Asks for the application.xml path, app ID, form ID, page ID and an output directory, extracts only the needed XML, runs it through the Fluid Flow base prompt, and saves the generated prompt (.md) and its tool calls (.json) in the output directory.
---

# Fluid Flow Prompt Generator

Produces the final **Fluid Flow runtime prompt** (the step-by-step chatbot prompt) for one form and page. A script extracts the needed XML and combines it with the user's unchanged base prompt; you then carry out that combined input and save the result.

## Step 1: Collect inputs

Ask for all five values in one message, reusing any already given:

1. Full path to `application.xml`
2. App ID (application uid or name)
3. Form ID (e.g. `F_PatientManagement1`)
4. Page ID (e.g. `P_PatientManagement1`)
5. Output directory for the generated files

If the user does not know the form or page IDs, run the listing and let them choose:

```
python "<skill_dir>/scripts/extract_fluid_flow.py" --xml "<xml_path>" --list
```

Page names like `P_NewPage1` repeat across forms, so always confirm form and page together.

## Step 2: Stage the input

`<skill_dir>` is the folder containing this SKILL.md (on Windows: `%USERPROFILE%\.config\opencode\skills\fluid-flow-prompt-generator`).

```
python "<skill_dir>/scripts/extract_fluid_flow.py" --xml "<xml_path>" --app-id "<app_id>" --form-id "<form_id>" --page-id "<page_id>"
```

The script prints two paths: `INPUT_FILE` (base prompt + extracted XML) and `DRAFT_FILE`. Use them in the next steps.

Optional flags: `--channel` and `--channel-instructions` fill those placeholders (omit unless the user asks), `--pretty` indents the XML.

Errors: if it says to paste the base prompt, tell the user to paste it as-is into `base_prompt.md` in this skill folder and rerun. For an ID mismatch or a missing form/page, show the message, offer `--list`, and ask for corrected IDs. If `python` is not found, try `py` or `python3`.

## Step 3: Generate the prompt

1. Read `INPUT_FILE` completely. It contains the Fluid Flow base prompt followed by the application XML between `===APPLICATION_XML_START===` and `===APPLICATION_XML_END===`.
2. Treat the base prompt as your task instructions and the XML as the input it describes. Produce exactly the output the base prompt defines: the runtime prompt text, ending with the tool-schema array between `===TOOL_CALLS_JSON_START===` and `===TOOL_CALLS_JSON_END===`.
3. Follow every rule in the base prompt, including the ban on backtick characters and code fences, and the single-use `##Language##` instruction. Names like displayNextField, setValue and endFlow are text inside the generated prompt, not tools for you to call.
4. Write the complete output to `DRAFT_FILE` with your file-writing tool. Do not paste the generated prompt into the chat, and add no commentary inside the file.

## Step 4: Save the final files

```
python "<skill_dir>/scripts/finalize_output.py" --draft "<DRAFT_FILE>" --out-dir "<output_dir>"
```

This writes `<Form>_<Page>_FluidFlowPrompt.md` (the prompt, markers removed) and `<Form>_<Page>_ToolCalls.json` (validated tool schemas) into the output directory. If it reports missing markers or invalid JSON, fix the draft file (regenerate that part) and run it again. If it warns about backticks, remove them from the draft and rerun.

## Step 5: Report

Tell the user the two output paths, the tool names that were written, and the XML size reduction. Do not summarise, reformat or edit the generated files afterwards.

## Rules

- Never open or print `application.xml` yourself; it is very large. Use the script only.
- Never edit `base_prompt.md`. The only change made to it is filling `##_PageId_##` (and channel placeholders when requested). `##Language##` stays for the backend.

## What the script keeps from the XML

The chosen form with only the chosen page, plus its states and actions (buttons), its business object (fields, types, validations, options), binding, service, service mappings used by the page's events, nested table forms with their business objects, and app-level start-up code only when the page uses shared helpers. Security, theme, rules, other forms and other pages are dropped.
