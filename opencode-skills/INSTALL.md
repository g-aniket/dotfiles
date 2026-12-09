# INSTALL

Instructions for an agent. Execute these steps in order on the target machine; do not improvise a
different layout.

## 0. Preconditions

| Need | Check | If missing |
|---|---|---|
| git | `git --version` | install git |
| Node 22+ | `node --version` | install Node 22 or newer |
| Python 3 | `python --version` (Windows) / `python3 --version` (Linux) | install Python 3 |
| Chrome, Edge or Chromium | present in the usual install path | install one |
| network | can reach github.com | required for the clone step |

Bash is required on Linux; PowerShell 5.1+ on Windows. On Linux, `rsync` is used when available and
`cp -a` otherwise.

## 1. Install

**Windows** (PowerShell, from the `opencode-skills/` folder):

```powershell
pwsh -File .\install\install.ps1
```

If `pwsh` is absent but Windows PowerShell is present:

```powershell
powershell -ExecutionPolicy Bypass -File .\install\install.ps1
```

**Linux / macOS** (from the `opencode-skills/` folder):

```bash
bash install/install.sh
```

Both installers:

1. Clone each source repo shallowly into `~/.cache/opencode-skills/<owner>__<name>`.
2. Copy the manifest selection into `~/.config/opencode/skills/<id>`.
3. Apply the Superpowers namespace rewrite.
4. Copy the personal skills from `local-skills/` into the same skills folder.
5. Copy `AGENTS.md` to `~/.config/opencode/AGENTS.md` **only if it does not already exist**.

Flags: `--skip-clone` / `-SkipClone` reuses the cache, `--skills-root <path>` / `-SkillsRoot <path>`
installs elsewhere.

## 2. Install the optional Python helpers

The Office/document skills shell out to Python. Without these they fail at use time:

```bash
python -m pip install --user python-pptx python-docx openpyxl pypdf
```

(`Pillow` and `python-pptx` are commonly already present; installing all four is harmless.)

## 3. Verify

Expect **90** skills, each with a `SKILL.md`:

```bash
ls ~/.config/opencode/skills | wc -l
find ~/.config/opencode/skills -maxdepth 2 -name SKILL.md | wc -l
```

Spot-check three that exercise different dependency paths:

```bash
node ~/.config/opencode/skills/design-taste-frontend/scripts/start.mjs --help     # prints usage
node ~/.config/opencode/skills/hallmark/scripts/sloplint.mjs --help              # prints usage
python -c "import docx, openpyxl, pypdf; print('python helpers ok')"
```

On Windows the equivalent checks are:

```powershell
(Get-ChildItem "$env:USERPROFILE\.config\opencode\skills" -Directory).Count
Test-Path "$env:USERPROFILE\.config\opencode\AGENTS.md"
node "$env:USERPROFILE\.config\opencode\skills\design-taste-frontend\scripts\start.mjs" --help
```

Finally confirm `~/.config/opencode/AGENTS.md` exists and starts with `# AGENTS.md`.

## 4. Report back

State: skills installed, whether `AGENTS.md` was created or left alone, which prerequisite checks
failed, and anything you skipped. Do not claim success without the counts from step 3.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `The process cannot access the file` on Windows | antivirus/indexer holds a handle | rerun; the installer stages the copy and merges over locks |
| `git clone failed` | no network or repo moved | check the URL in `manifest/skills.tsv` |
| Skill folder exists but is empty | interrupted copy | rerun with `-SkipClone` |
| `node: command not found` | Node missing | install Node 22+; most skills still work without it |
| Office skill errors on import | Python helpers missing | step 2 |
| `gate.mjs` says `GATE: OFF` | no build armed in that project | run the arm command from the skill's SKILL.md first |

## Do not

- Do not install into `~/.claude/skills` as the primary location. OpenCode reads
  `~/.config/opencode/skills`; the Claude path is only a compatibility fallback.
- Do not add `"type": "module"` to `~/.config/opencode/package.json` to silence the
  `MODULE_TYPELESS_PACKAGE_JSON` warning from `design-taste-frontend`. It is cosmetic.
- Do not delete skills that are not in the manifest. They are the user's own work.


