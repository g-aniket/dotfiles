# opencode-skills

Portable setup for my OpenCode agent skills — one repo I can point a fresh machine at and get the
same arsenal back. Sibling repos hold the per-device configs (hyprland, umbriel, …); this one holds
the skills and the behavioural rules.

- **Works on:** Windows (PowerShell 5.1+) and Linux/macOS (bash + git)
- **Runtime needs:** git, Node 22+ for a handful of skills, Python 3 for the Office skills,
  Chrome/Edge for the browser-gated ones
- **Installs to:** `~/.config/opencode/skills/`, plus `~/.config/opencode/AGENTS.md`

## Use it on a new device

Open OpenCode in this `opencode-skills/` folder and say:

> Read INSTALL.md and set this up on this machine.

The agent follows INSTALL.md, runs `install/install.ps1` (Windows) or `install/install.sh`
(Linux/macOS), then verifies the result.

## What is in here

| Path | Purpose |
|---|---|
| `AGENTS.md` | The four Karpathy rules, loaded globally on every session |
| `INSTALL.md` | Step-by-step instructions written for an agent to execute |
| `install/install.ps1` | Windows installer/updater |
| `install/install.sh` | Linux/macOS installer/updater |
| `manifest/skills.tsv` | Machine-readable: source repo, path, installed id, license |
| `snapshot/` | A copy of every installed `SKILL.md`, for reference and diffing |

`snapshot/` is a record, not the install source. The installers re-clone upstream so you get the
current upstream content; the snapshot shows what was installed when this was last updated and
keeps the repo readable without cloning.

## Sources

Every skill is MIT, Apache-2.0, or CC-BY-4.0. Nothing here is non-commercial or unlicensed — see
`manifest/skills.tsv` for the per-skill row and `LICENSES.md` for the reasoning, including what was
deliberately rejected.

## Patches applied on install

1. **Superpowers namespace** — upstream writes `superpowers:<id>`; the installer rewrites those
   references to bare skill IDs so they resolve globally. The regex only matches the colon form,
   so `docs/superpowers/` and `.superpowers/sdd/` paths are untouched.
2. **Skill IDs follow frontmatter** — where the folder name and the frontmatter `name:` differ
   (`taste-skill` → `design-taste-frontend`), the installed folder takes the frontmatter name so
   `@design-taste-frontend` resolves.

## Local skills

`local-skills/` holds two kinds of skill that upstream cannot reproduce:

- **Personal** — `ai-operator-coding-standards`, `api-guide-writer`,
  `fluid-flow-prompt-generator`, `docsmith-brand`.
- **Vendored imports** — 12 design/diagnostic skills that were installed locally without a
  recorded upstream repo (`color-systems`, `ui-animation`, `web-typography`, `unslop`, …). They are
  stored here in full so a rebuild does not lose them. If an upstream source is identified later,
  move the entry into the installer manifest instead.

Edit them here, not only on one machine.

## Updating

Run the installer again. It re-clones every source into `~/.cache/opencode-skills` and overwrites
the managed skill folders. Skills you wrote yourself are not in the manifest, so they are never
touched.
