# Global Skills — Windows Setup

**Location:** `C:\Users\Aniket\.config\opencode\skills\`
**Installed:** 90 skills from 15 sources, plus global always-on rules
**Platform:** Windows + OpenCode
**Last updated:** 2026-11-15

This folder is loaded automatically by OpenCode in every project. This document lives in
`_documentation/` on purpose: OpenCode only treats `skills/<id>/SKILL.md` as a skill, so this
guide is never advertised to the model.

---

## 1. TL;DR

- Describe the task and the right skill is usually advertised automatically.
- Force a skill with `@skill-id` (for example `@grilling`) or "use the `impeccable` skill".
- **Write the minimum.** `~/.config/opencode/AGENTS.md` enforces assumptions, simplicity,
  surgical diffs, and verification on every turn.
- **Start creative work with `brainstorming` or `grilling`.**
- **Before saying "done", use `verification-before-completion`.** No claims without command output.
- Marketing / company / landing pages: `design-taste-frontend` (or `hallmark` for its theme draw).
  Product UI / existing UI: `impeccable`.
- Client work: `grilling` → `to-spec` → `to-tickets` → ship.
- OSS: run the `oss-*` pipeline in order.
- Freelance: `upwork-job-qualifier` before spending Connects.
- Documents: `pptx` / `docx` / `xlsx` / `pdf` — decks, reports, spreadsheets, PDF surgery.
- Video: `hyperframes` (+ `media-use`) renders HTML/React to MP4.
- Security: `security-review` before merge, `security-threat-model` for design,
  `differential-review` for a diff, `sharp-edges` for API ergonomics.
- Visual artifacts: `canvas-design` (posters, PNG/PDF art), `brand-guidelines`, `theme-factory`.
- Browser verification: `webapp-testing` (Playwright).
- Accessibility: `accessibility-engineering`. Performance: `performance-optimization`.
- Shipping: `shipping-and-launch` (release) + `launch` (campaign) + `copywriting` (page copy).
- API work: `api-and-interface-design`. CI: `ci-cd-and-automation`.

---

## 2. How skills work here

- A skill is a folder containing `SKILL.md` plus optional `references/`, `scripts/`, `assets/`.
- The **folder name is the skill ID** (case-sensitive). `grilling/` → `@grilling`.
- The `description` in frontmatter is what the model sees when deciding whether to load it.
- Edits are picked up automatically. Restart or `/reload` if something looks stale.
- Precedence: project `.opencode/skills` overrides global `~/.config/opencode/skills`.
- To hide a skill from auto-invocation but keep it usable explicitly:

```yaml
---
name: my-skill
description: ...
metadata:
  opencode/autoinvoke: false
---
```

### 2.1 Global always-on rules (not a skill)

`C:\Users\Aniket\.config\opencode\AGENTS.md` is loaded into **every** session, in every
project, before any skill is chosen. It carries the four Karpathy guidelines: think before
coding, simplicity first, surgical changes, goal-driven execution.

- Source: `forrestchang/andrej-karpathy-skills` (`CLAUDE.md`), used verbatim.
- Project-level `AGENTS.md` files add to it; they do not replace it.
- It is intentionally short — it costs context on every turn. Keep it that way.
- `boring-engineering` is the step-by-step version for moments where the agent is about to
  over-build something.
- The updater script never touches this file, so your edits survive updates.

---

## 3. Installed inventory

### 3.1 Core workflow — `obra/superpowers` (15 skills)

| Skill ID | Use when |
|---|---|
| `using-superpowers` | Start of any session |
| `brainstorming` | Before any new feature, component, or plan |
| `writing-plans` | You have a spec and a multi-step task |
| `executing-plans` | Plan is approved, execute inline |
| `subagent-driven-development` | Plan has independent, parallel tasks |
| `test-driven-development` | Before writing implementation code |
| `systematic-debugging` | Any bug, failure, or unexpected behavior |
| `requesting-code-review` | Before merge or after a major feature |
| `receiving-code-review` | You get review feedback |
| `verification-before-completion` | Before "done", commit, or PR |
| `finishing-a-development-branch` | Tests pass, work is complete |
| `using-git-worktrees` | Isolated feature work |
| `dispatching-parallel-agents` | 2+ independent tasks |
| `writing-skills` | Creating or editing a skill |
| `diagnosing-superpowers` | A session went badly |

> Cross-references were rewritten from `superpowers:<id>` to `<id>` so they resolve as global
> skills. If you later install the official Superpowers plugin, remove these copies first to
> avoid duplicate IDs.

### 3.2 Planning, specs & communication — `mattpocock/skills` (8 skills)

| Skill ID | Use when |
|---|---|
| `grilling` | Stress-test a plan, price, or idea |
| `grill-me` | Explicit alias for `grilling` |
| `to-spec` | Conversation has enough detail |
| `to-tickets` | Spec exists, work needs breakdown |
| `pr` | Opening a pull request |
| `code-review` | Reviewing a branch/PR/WIP |
| `research` | You need primary-source facts |
| `domain-modeling` | Naming, glossary, ADRs |

### 3.3 Design & anti-AI-slop

| Skill ID | Source | Use when |
|---|---|---|
| `design-taste-frontend` | `Leonxlnx/taste-skill` (MIT) | Building or redesigning a **company site, landing page, SaaS/product page** — the lead skill. Deals palette, type pairing and hero from a history file so pages never repeat, then enforces it with a real-browser gate |
| `hallmark` | `Nutlope/hallmark` (MIT) | Marketing page via theme draw + `sloplint`. Secondary to `design-taste-frontend` |
| `impeccable` | `pbakaus/impeccable` (Apache-2.0) | Designing, redesigning, critiquing, auditing, or polishing **product UI** (dashboards, settings, forms, onboarding) |

**Routing — pick one, don't stack them:**

| Situation | Skill |
|---|---|
| Build/redesign a landing, company, SaaS or product page | `design-taste-frontend` |
| Same, but you want the Hallmark theme draw / `sloplint` route | `hallmark` |
| Existing product UI: critique, audit, polish | `impeccable` |
| "It keeps looking like the last one I built" | `design-taste-frontend` (the deal + history files are the fix) |

Hallmark creates marketing surfaces, Impeccable critiques product surfaces, and
`design-taste-frontend` is the one that *enforces* its own output. Running it alongside Hallmark
on the same page in the same pass is the one combination to avoid.

### 3.4 Open-source contribution — `chiruu12/OSS-Skills` (15 skills)

`oss-evaluate-repo`, `oss-explore-repo`, `oss-find-issue`, `oss-find-real-issues`,
`oss-learn-stack`, `oss-prep-to-contribute`, `oss-setup-dev-env`, `oss-contribute`,
`oss-write-tests`, `oss-write-docs`, `oss-debug-ci`, `oss-submit-pr`, `oss-post-pr`,
`oss-review-prs`, `oss-second-contribution`.

### 3.5 Freelance business — `abullaisi/upwork-skills` (5 skills)

`upwork-job-qualifier`, `upwork-proposal-writer`, `upwork-invitation-responder`,
`upwork-client-messenger`, `upwork-profile-optimizer`.

### 3.6 Code minimalism — `alvindemesadev/boring-engineering` (1 skill)

`boring-engineering` — 5-step gate: requirement filter (YAGNI) → reuse check → simplest correct
implementation → abstraction check (practical DRY) → final review.

### 3.7 Documents, decks & browser verification — `anthropics/skills` (9 skills, Apache-2.0)

| Skill ID | Use when |
|---|---|
| `pptx` | Any `.pptx`/`.potx`: decks, pitch decks, reading or editing slides |
| `docx` | Word documents, reports, memos, letterheads, tracked changes |
| `xlsx` | Spreadsheets: create, clean, formula, chart, CSV/TSV conversion |
| `pdf` | Merge, split, extract, watermark, forms, OCR, encrypt |
| `webapp-testing` | Playwright-driven checks of a local web app, screenshots, console logs |
| `canvas-design` | Posters and static art as PNG/PDF |
| `brand-guidelines` | Apply a defined brand palette/typography to an artifact |
| `theme-factory` | 10 preset themes, or a generated one, applied to slides/docs/pages |
| `frontend-design` | Distinctive visual direction for new UI (see §3.3 routing) |

**Prerequisites:** `python-pptx`, `python-docx`, `openpyxl`, `pypdf`. Installed on this machine via
`python -m pip install --user …`. Rendering to images additionally wants LibreOffice; without it
the skills still edit files, they just cannot preview them.

### 3.8 Security — `waybarrios/opencode-power-pack` (5 skills, MIT)

| Skill ID | Use when |
|---|---|
| `security-review` | Focused review of pending git changes for real vulnerabilities, pre-merge |
| `security-threat-model` | Repo-grounded threat model: assets, trust boundaries, abuse paths |
| `differential-review` | Security review of a diff, with `git blame` context and blast radius |
| `sharp-edges` | Error-prone APIs, footgun configs, "secure by default" checks |
| `insecure-defaults` | Hardcoded secrets, weak auth, fail-open defaults |

### 3.9 Video — `heygen-com/hyperframes` (2 skills, Apache-2.0)

| Skill ID | Use when |
|---|---|
| `hyperframes` | Make/edit/render any video as HTML→MP4: launch films, explainers, clips, captions |
| `media-use` | Source music, SFX, images, icons, voiceover, avatars for a video |

**Prerequisites:** the HyperFrames CLI (`npx hyperframes …`) and `ffmpeg` on PATH. Without them the
skill can still plan and write the composition; it cannot render.

### 3.10 Design systems & interface craft (10 skills, MIT)

| Skill ID | Use when |
|---|---|
| `color-systems` | OKLCH tonal scales, semantic vs primitive tokens, dark mode, contrast |
| `web-typography` | Typeface pairing, modular scale, `clamp()`, font loading, CLS |
| `icon-systems` | SVG icons, sprites, SVGR, `currentColor`, accessible labels |
| `illustration-flat` | Flat vector people/scenes as SVG cards |
| `ui-animation` | Durations, easing, enter/exit, FLIP, reduced motion |
| `view-transitions` | View Transitions API, shared elements, MPA transitions |
| `skeleton-screens` | Loading states, thresholds, skeletons that match layout |
| `responsive-design` | Fluid grids, container queries, breakpoints, touch |
| `unslop` | Turn AI-looking UI into a designed screen (CC-BY-4.0, credit kept in SKILL.md) |
| `drawio` | Diagrams: flowchart, architecture, ER, sequence, wireframes |

### 3.11 Diagnostics & personal (3 skills)

| Skill ID | Use when |
|---|---|
| `log-analysis` | Route a log dump to one evidence packet before diagnosing |
| `readonly-audit` | Read-only security/log/dependency audit of a live host or repo |
| `docsmith-brand` | Brand/icon/chrome rules for the Docsmith desktop app |

Personal, machine-agnostic skills also live here: `ai-operator-coding-standards`,
`api-guide-writer`, `fluid-flow-prompt-generator`. They are not from upstream and are never
overwritten by the updater.

### 3.12 Engineering breadth — `addyosmani/agent-skills` (5 skills, MIT)

| Skill ID | Use when |
|---|---|
| `accessibility-engineering` | WCAG 2.2 AA audit and remediation; axe-core/pa11y, keyboard and screen-reader passes |
| `performance-optimization` | Core Web Vitals, profiling, N+1 queries, "why is this slow" |
| `api-and-interface-design` | REST/GraphQL contracts, module boundaries, frontend↔backend types |
| `ci-cd-and-automation` | Actions pipelines, quality gates, test runners, deploy strategy |
| `shipping-and-launch` | Pre-launch checklist, monitoring, staged rollout, rollback |

`shipping-and-launch` is the *release* side; `launch` below is the *campaign* side. They are
complementary, not duplicates.

### 3.13 Marketing, copy & analytics — `coreyhaines31/marketingskills` (3 skills, MIT)

| Skill ID | Use when |
|---|---|
| `copywriting` | Page copy (home, landing, pricing, feature), headline choice, claim substantiation |
| `launch` | Product Hunt, waitlists, beta/early access, announce timing, launch checklist |
| `analytics` | Tracking plans, GA4/GTM/PostHog, event naming, "is this metric computed right" |

Installed from a 54-skill marketing library; the other 51 are deliberately left out.

### 3.14 Components & test authoring

| Skill ID | Source | Use when |
|---|---|---|
| `shadcn` | `shadcn-ui/ui` (MIT) | Adding, fixing, styling or composing shadcn/ui components; presets; `components.json` |
| `playwright-best-practices` | `currents-dev/…` (MIT) | Writing Playwright suites, POM, flaky tests, CI, auth, accessibility |
| `semgrep` | `waybarrios/opencode-power-pack` (MIT) | Real SAST pass; use `security-review` for the manual LLM audit |

`playwright-best-practices` is the weakest-provenance pick (~450 ★). It is here because it fills a
real gap — none of the other skills teach test-suite authoring — and is MIT. Drop it if it
disappoints; `webapp-testing` still covers running a browser.

---

## 4. Playbooks

### A. New freelance project

1. `@grilling` — interrogate the brief until every decision is explicit.
2. `to-spec` → `to-tickets`.
3. `writing-plans` → `using-git-worktrees`.
4. `test-driven-development` — build ticket by ticket.
5. `systematic-debugging` when something breaks.
6. `code-review` + `verification-before-completion`.
7. `finishing-a-development-branch`.

### B. SaaS feature or product change

`brainstorming` → `domain-modeling` → `writing-plans` →
`subagent-driven-development` (parallel) or `executing-plans` (inline) →
`test-driven-development` → `systematic-debugging` → `code-review` →
`verification-before-completion`.

### C. Landing page, portfolio, or marketing UI

1. Pick the surface: `design-taste-frontend` for a company/landing/product page (the default),
   `impeccable` for product/dashboard UI, `hallmark` only if you specifically want its theme draw.
2. Deal the palette, type pairing, hero and moments — don't choose them by taste.
3. Build with the skill's direction and gates.
4. Run the mechanical checks (see §5). For `design-taste-frontend`, `gate.mjs` must reach
   `GATE: PASS`.
5. Finish with `impeccable polish` for product UI.

### D. Open-source contribution

`oss-evaluate-repo` → `oss-find-issue` or `oss-find-real-issues` → `oss-prep-to-contribute` →
`oss-explore-repo` / `oss-learn-stack` → `oss-setup-dev-env` → `oss-contribute` →
`oss-debug-ci` if CI fails → `oss-submit-pr` → `oss-post-pr` → `oss-second-contribution`.

### E. Freelance pipeline

`upwork-profile-optimizer` (quarterly) → `upwork-job-qualifier` (every job) →
`upwork-proposal-writer` → `upwork-client-messenger` mid-contract.

### F. Before adding an abstraction

`boring-engineering` — run the requirement → reuse → simplicity → abstraction gate. If it
survives, build it; if not, ship the direct version and note when it would become worth adding.

---

## 5. Design tooling on Windows

### design-taste-frontend (tasteskill)

- Skill folder: `C:\Users\Aniket\.config\opencode\skills\design-taste-frontend\`
- **Requires Node 22+ and Chrome, Edge or Chromium.** Both present here (Node 22.19, Chrome, Edge).
  The scripts are dependency-free `.mjs` — **no `npm install`** — they spawn Chrome themselves
  and drive it over CDP.
- Invoke as `@design-taste-frontend` or "use the taste skill to build this landing page".
- The folder is `skills/taste-skill` upstream, but the installed ID is the frontmatter `name:`,
  which is `design-taste-frontend`. Same thing, different name than the repo.
- **The deal is the point.** These keep a history file so consecutive pages differ:

  ```powershell
  node <skill>\assets\layout\deal.mjs --type <page-type> --has <photo,ui,film,object,setting> --history .taste-skill\layout-history.json
  node <skill>\scripts\start.mjs deal --page <kind> --trade <trade> --history .taste-skill\history.json
  node <skill>\scripts\moments.mjs pick --page <kind> --count 1|2 --photo --history .taste-skill\history.json
  ```

  Never pick a palette "by taste" when the skill says deal it — the history file is what stops the
  recurring look you're trying to avoid.
- **The gate** runs headless Chrome at 1440/1024/820/768/390/320, walks the page at 320 for
  overflow and tap-size, and runs `copy-lint` on the actual words:

  ```powershell
  node <skill>\scripts\gate.mjs index.html
  ```

  It must end in `GATE: PASS` (or `GATE: OPEN` after three rounds). `GATE: SETUP` means no page
  exists yet; `GATE: ERROR`/`GATE: OFF` means the checks couldn't run — report it, don't rerun.
- A FAIL you believe is false gets a waiver with a reason in `.taste-skill\waivers.json`, never a
  disabled check. Never edit the skill's own `assets\` or `scripts\` to clear a gate.
- Its frontmatter ships a Claude Code `Stop` hook. OpenCode ignores `hooks:`, so it is inert here —
  leave the file unmodified.
- Optional: `ffmpeg` on PATH for video moments. Not required.

### Impeccable

- Skill folder: `C:\Users\Aniket\.config\opencode\skills\impeccable\`
- **Windows-native launcher ships with the skill:** `scripts\impeccable.cmd`. Use it instead of
  `scripts\impeccable` — upstream says the same ("On a Windows shell without `sh`, call
  `impeccable.cmd` instead").
- The launcher runs a self-contained binary, downloaded once on first run. No Node required.
- Commands: `init`, `shape`, `critique`, `audit`, `polish`, `bolder`, `quieter`, `distill`,
  `harden`, `document`, `extract`, `live`, `generate`.
- Reference text hardcodes `.opencode/skills/impeccable/scripts/...`. That path only resolves
  from a project that vendors the skill. Use the absolute skill folder above as `<skill-base-dir>`.

### Hallmark

- Skill folder: `C:\Users\Aniket\.config\opencode\skills\hallmark\`
- For **new** pages only. It refuses to touch an existing design unless you name it.
- Static check:
  `node "$env:USERPROFILE\.config\opencode\skills\hallmark\scripts\sloplint.mjs" <file>`
- Rendered check needs `npm i -g puppeteer-core` (Chrome is installed on this machine):
  add `--render`.
- Theme helpers: `theme.mjs deal|draw|scaffold|photos`, `capture.mjs` for screenshots.

### Anti-slop checklist (when you don't want a full skill)

- No default Inter + purple gradient + rounded-card sameness.
- One clear type scale; no five font families.
- Contrast checked, not guessed.
- Real product imagery or none; no generic stock-photo hero.
- Every section earns its place; delete one before adding one.
- Mobile checked at 375px, not just desktop.

---

## 6. Bash-dependent skills

Three skills ship POSIX shell scripts. They run because `C:\Program Files\Git\bin` is on your
user PATH, so `bash` resolves to **Git Bash** — not the WSL stub at `C:\Windows\System32\bash.exe`.

| Skill | Scripts |
|---|---|
| `subagent-driven-development` | `scripts/sdd-workspace`, `scripts/task-brief`, `scripts/review-package` |
| `brainstorming` | `scripts/start-server.sh`, `scripts/stop-server.sh` |
| `systematic-debugging` | `find-polluter.sh` |

Verify after opening a **new** terminal:

```powershell
Get-Command bash | Select-Object Source   # expect C:\Program Files\Git\bin\bash.exe
```

If it points at `System32`, Git Bash is not first on PATH — reorder or invoke
`& 'C:\Program Files\Git\bin\bash.exe' script.sh` directly.

Everything else (all `oss-*`, `upwork-*`, `hallmark`, `impeccable`, `boring-engineering`,
the Markdown-only superpowers and mattpocock skills) has no shell dependency.

---

## 7. Maintenance

### Update everything

```powershell
pwsh -File "$env:USERPROFILE\.config\opencode\skills\_documentation\update-skills.ps1"
```

The portable copy lives at `C:\Users\Aniket\dev\dotfiles\opencode-skills` and is pushed to
`github.com/g-aniket/dotfiles` (an umbrella repo — `opencode-skills/` is one sibling folder among
the planned `hyprland/`, `umbriel/` and other machine setups). On a new machine, clone `dotfiles`,
open `opencode-skills/` and say "read INSTALL.md and set this up". That folder carries `AGENTS.md`,
both installers, a `manifest/skills.tsv` and a `snapshot/` of every `SKILL.md`.

The script is data-driven from a manifest inside it. It re-clones each upstream repo into
`C:\Users\Aniket\.cache\opencode-skills\` (~150 MB, deliberately outside the skills folder),
copies the same selection, re-applies the Superpowers namespace rewrite, and **overwrites local
edits** to managed skill folders. Edit your own skills outside the managed folders, or fork and
change the script.

Flags:

| Flag | Effect |
|---|---|
| `-SkipClone` | Reuse the existing cache; no network fetch |
| `-SkillsRoot <path>` | Install somewhere else |
| `-CacheDir <path>` | Move the repository cache |

Skills you authored yourself (`ai-operator-coding-standards`, `api-guide-writer`,
`fluid-flow-prompt-generator`) are not in the manifest and are never touched.

### Add one skill manually

```powershell
New-Item -ItemType Directory "$env:USERPROFILE\.config\opencode\skills\my-skill"
```

Minimum frontmatter:

```yaml
---
name: my-skill
description: Use when ... (this is the trigger, make it specific)
---
```

### Remove a skill

```powershell
Remove-Item "$env:USERPROFILE\.config\opencode\skills\<skill-id>" -Recurse
```

### Troubleshooting

| Symptom | Check |
|---|---|
| Skill not advertised | Has a `description`? Is the file at `<id>\SKILL.md`? Is `autoinvoke: false` set? |
| Wrong skill loads | Duplicate ID: a project `.opencode/skills` copy overrides global |
| Script fails | Is `bash` resolving to Git Bash, not WSL? See §6 |
| `sloplint --render` fails | `npm i -g puppeteer-core`, and Chrome must be installed |
| `MODULE_TYPELESS_PACKAGE_JSON` warning from `design-taste-frontend` | Cosmetic only — Node re-parses `assets\effects\fx.js` as ESM. Ignore it; do not add `"type": "module"` to the `opencode` config `package.json` |
| `gate.mjs` prints `GATE: OFF` | No build armed in the current folder. Run `gate.mjs --start index.html --kind <kind> ...` from the project first |
| Model ignores a skill | Description too vague, or too many similar skills competing |

---

## 8. Licensing

| Source | License | Note |
|---|---|---|
| `obra/superpowers` | MIT | Copy-based install; remove before adding the official plugin |
| `mattpocock/skills` | MIT | |
| `Nutlope/hallmark` | MIT | |
| `pbakaus/impeccable` | Apache-2.0 | |
| `Leonxlnx/taste-skill` | MIT | Installed as `design-taste-frontend`; needs Node 22+ and a Chromium browser |
| `chiruu12/OSS-Skills` | MIT | |
| `abullaisi/upwork-skills` | MIT | |
| `alvindemesadev/boring-engineering` | MIT | |
| `anthropics/skills` | Apache-2.0 per skill | `LICENSE.txt` travels inside each skill folder |
| `waybarrios/opencode-power-pack` | MIT | OpenCode-native; 5 of its 55 skills installed |
| `heygen-com/hyperframes` | Apache-2.0 | Clone with `--sparse`; the repo is ~570 MB |
| `heydamir/unslop` | CC-BY-4.0 | Attribution kept in `SKILL.md`; do not strip it |
| 13 design/diagnostic skills | mixed, see each `SKILL.md` | Imported in a later batch; upstream repo not recorded per skill |
| `addyosmani/agent-skills` | MIT | 123k ★; 5 of 26 skills installed |
| `coreyhaines31/marketingskills` | MIT | 65k ★; 3 of 54 skills installed |
| `shadcn-ui/ui` | MIT | Official shadcn skill; repo cloned sparse (`skills/`) |
| `currents-dev/playwright-best-practices-skill` | MIT | ~450 ★ — the weakest-provenance pick, kept for the gap it fills |

**Deliberately not installed:** the four `gitnexus-*` skills (`abhigyanpatwari/GitNexus`).
GitNexus is **PolyForm Noncommercial 1.0.0**, not open source, which makes it a poor default on
a machine used for paid client work. If you ever want them: run `npx gitnexus analyze` per repo,
add the skills, and set `metadata: opencode/autoinvoke: false` since they need a per-repo index
before they do anything useful.

---

## 9. Not installed (add when the need appears)

| Repo | Add when |
|---|---|
| `anthropics/skills` — `skill-creator` | You repeat the same workflow 3+ times |
| `waybarrios/opencode-power-pack` — `ai-slop` | You want a second, style-agnostic anti-slop gate beside `design-taste-frontend` |
| `waybarrios/opencode-power-pack` — `semgrep`, `codeql`, `sarif-parsing` | You start consuming SARIF output from a scanner |
| `tw93/Waza` | Superpowers feels heavy for a small task |
| GitNexus full set (`plan`, `work`, `review`, `refactoring`) | You accept the noncommercial license |

To add one, append an entry to the `$sources` manifest in `update-skills.ps1` and re-run it —
that keeps updates reproducible instead of hand-copied.
