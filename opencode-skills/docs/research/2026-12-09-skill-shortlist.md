# Skill shortlist for OpenCode — 2026-12-09

Decision-ready shortlist of skills to add to `~/.config/opencode/skills/`, ranked by expected value for this user's actual work: freelance client delivery, OSS contribution, heavy frontend/UI, client docs and decks, security review before shipping, and launch assets.

**How this was verified.** Every candidate repo was fetched from `https://api.github.com/repos/<owner>/<repo>` for `license`, `stargazers_count`, `pushed_at` and `archived`. Every recommended `SKILL.md` path was opened from a depth-1 clone (or raw.githubusercontent.com) before inclusion. The three "advertised but missing" skills were confirmed absent from disk. No files in the skills directory were touched.

Star counts on this GitHub instance run unusually high across the board (a generic helper repo shows 494k), so stars are used as a *relative* signal, not an absolute one.

---

## 1. Summary

| # | Skill | Source repo | Stars | License | Why it earns a slot | Replaces / complements |
|---|-------|-------------|-------|---------|---------------------|------------------------|
| 1 | `accessibility-engineering` | addyosmani/agent-skills | 123,727 | MIT | WCAG 2.2 AA audit + remediation with pinned axe-core/pa11y, severity triage, manual keyboard/screen-reader pass. The missing advertised `accessibility` skill. | Complements `color-systems` and `web-typography`; replaces the absent `accessibility` |
| 2 | `shadcn` | shadcn-ui/ui | 130,347 | MIT | Official shadcn skill: CLI-aware component search/add/compose, registries, presets, design-system and `DESIGN.md` application. The missing advertised `shadcn` skill. | Complements `frontend-design`, `design-taste-frontend`; replaces absent `shadcn` |
| 3 | `copywriting` | coreyhaines31/marketingskills | 65,365 | MIT | Diagnoses blank brief vs. real voice vs. point edit, rewrites page copy, bans AI tells, refuses unsupportable claims. | Complements `design-taste-frontend`/`unslop`; no copy skill installed |
| 4 | `performance-optimization` | addyosmani/agent-skills | 123,727 | MIT | Core Web Vitals targets, profiling, N+1 and query fixes, frontend + backend. | Complements `skeleton-screens`, `ui-animation` |
| 5 | `semgrep` | waybarrios/opencode-power-pack | 562 | MIT (upstream MIT) | Real SAST with Trail of Bits / 0xdea / Decurity rulesets, SARIF merge, telemetry off. Deterministic gate before the LLM review. | Complements `security-review`, `differential-review` |
| 6 | `playwright-best-practices` | currents-dev/playwright-best-practices-skill | 453 | MIT | Suite authoring, POM vs. fixtures, flaky-test debugging, sharding, CI. The missing advertised skill. | Complements `webapp-testing` (ad-hoc browser checks); replaces absent `playwright-best-practices` |
| 7 | `api-and-interface-design` | addyosmani/agent-skills | 123,727 | MIT | REST/GraphQL endpoints, typed I/O schemas, versioning, module boundaries, Hyrum's Law. | Complements `api-guide-writer` (design vs. document) |
| 8 | `analytics` | coreyhaines31/marketingskills | 65,365 | MIT | Tracking plans, event naming, GA4/GTM/Mixpanel/PostHog, UTM discipline, metric-math traps. | New capability; pairs with client launch and go-to-market work |
| 9 | `ci-cd-and-automation` | addyosmani/agent-skills | 123,727 | MIT | GitHub Actions, quality gates, preview deploys, deployment strategies, rollback. | Complements `oss-debug-ci` (debugging CI vs. setting it up) |
| 10 | `deprecation-and-migration` | addyosmani/agent-skills | 123,727 | MIT | Expand/contract schema migrations, dual-write, backfill, deprecation and sunset decisions. | Complements `domain-modeling` (ADRs) and `boring-engineering` |

Five picks come from one repo. That is a feature, not a bug: `addyosmani/agent-skills` is MIT, harness-agnostic (zero references to Task/Skill/TodoWrite/Claude Code in the five chosen skills), 26 coherent skills, and installs in one pass.

---

## 2. Ranked shortlist

### 1. `accessibility-engineering`

> "Audits existing interfaces for WCAG 2.2 AA conformance and remediates the violations found. Use when auditing a page or component for accessibility, running axe-core or pa11y, triaging a11y violations, or checking screen reader and contrast issues before shipping."

- **Gap:** the user's setup advertises an `accessibility` skill that is not on disk (verified: absent from `~/.config/opencode/skills`). Every client site and product UI needs this; it is also a legal exposure item on freelance contracts.
- **What is actually in it:** 4-phase workflow (route new UI work → automated audit → manual keyboard/screen-reader pass → remediate), severity model (Critical/Serious/Moderate/Minor), false-positive verification, `references/shared/accessibility-checklist.md`, and `scripts/audit-a11y.sh` that pins `@axe-core/cli@4.13.0` and `pa11y@9.1.1` and fails loudly if either produces no valid report.
- **Evidence:** repo `addyosmani/agent-skills`, MIT, 123,727 stars, `pushed_at` 2026-12-03, not archived, 26 skills. Author is Addy Osmani (Google Chrome). The skill carries a script and a checklist rather than prose only.
- **Install:** copy `skills/accessibility-engineering/` → `%USERPROFILE%\.config\opencode\skills\accessibility-engineering\`
- **Runtime deps:** Node/npx (axe-core CLI, pa11y), bash for the helper script (Git Bash or WSL on Windows), a running URL or local file.
- **Caveat:** `SKILL.md` Phase 1 points at `../frontend-ui-engineering/SKILL.md`. If installed alone that one link dangles; it is a "for construction guidance, use that skill" pointer, not required content. Either ignore it or install the sibling — but the sibling overlaps the installed `frontend-design`, so install alone.

### 2. `shadcn`

> "Manages shadcn components and projects - adding, searching, fixing, debugging, styling, and composing UI, including chat interfaces. Provides project context, component docs, and usage examples. Applies when working with shadcn/ui, component registries, presets, --preset codes, or any project with a components.json file. Also triggers for "shadcn init", "create an app with --preset", "switch to --preset", and for building a design system or applying a DESIGN.md or brand spec to shadcn/ui, including with UI SDK (`--base ui-sdk`)."

- **Gap:** the advertised `shadcn` skill is not on disk. For React product UI, shadcn is the default component layer, and the difference between an agent that guesses Tailwind classes and one that uses the project's actual registry, presets and semantic tokens is large.
- **What is actually in it:** 22 KB `SKILL.md` plus `cli.md` (17 KB), `design-system.md` (22 KB), `design-system-page.md`, `registry.md`, `mcp.md`, `customization.md`, `rules/`, `assets/`, `agents/`, `scripts/`, `evals/`. Rules include: use existing components first, compose don't reinvent, built-in variants before custom styles, semantic colors only.
- **Evidence:** official `shadcn-ui/ui` repo, MIT, 130,347 stars, `pushed_at` 2026-12-08, not archived. `skills/` contains `shadcn/` and `migrate-radix-to-base/`.
- **Install:** copy `skills/shadcn/` → `~/.config/opencode/skills/shadcn/`
- **Runtime deps:** Node + `npx shadcn@latest`; a project with `components.json`; network access to the registry.
- **Caveat:** written for Claude Code. It uses one `!`npx shadcn@latest info --json`` dynamic-context block and `allowed-tools` frontmatter, neither of which OpenCode expands. The agent can simply run that command itself; nothing else in the skill depends on Claude-specific behavior.

### 3. `copywriting`

> "When the user wants to write or rewrite page copy (homepage, landing, pricing, feature), or asks which headline, promise, or message to lead with. Diagnoses the input first (blank brief, real voice, or point edit) and changes only what it calls for. Claims must be supportable; a declined claim names the evidence that would unlock it. No AI tells like 'it's not X, it's Y' or 'no X, no Y, no Z'. For editing, see copy-editing. For emails, see emails. For the offer, see offers."

- **Gap:** explicit — "copywriting / marketing copy beyond design skills". The user has eight design skills and no copy skill. Landing pages live or die on the headline, and the installed design skills explicitly stop at layout/aesthetics.
- **What is actually in it:** a diagnosis step (blank brief vs. real voice vs. point edit), claim substantiation, an AI-tells ban list, `references/ai-tells.md`, `references/copy-frameworks.md`, `references/natural-transitions.md`, and `evals/evals.json`.
- **Evidence:** `coreyhaines31/marketingskills`, MIT, 65,365 stars, `pushed_at` 2026-12-09, not archived, 53 skills. Per-skill evals and reference files, not a single prompt. Author is Corey Haines (SwipeFiles), a known operator in this niche.
- **Install:** copy `skills/copywriting/` → `~/.config/opencode/skills/copywriting/`
- **Runtime deps:** none.
- **Why this over `blader/humanizer`:** humanizer only de-AI-ifies existing Spanish/English copy. This one produces the copy and enforces the same no-AI-tells rule.

### 4. `performance-optimization`

> "Optimizes application performance across frontend, backend, queries, and databases. Use when performance requirements exist, when you suspect performance regressions, when Core Web Vitals or load times need improvement, when N+1 query patterns need fixing, or when profiling reveals bottlenecks. Use when asked why code is slow or how to make it fast, even when the code is pasted inline and the fix looks obvious."

- **Gap:** no performance skill is installed. Client landing pages are judged on LCP/CLS/INP; product UI gets "it feels slow" tickets.
- **What is actually in it:** explicit Core Web Vitals targets (Lighthouse ≥ 90 etc.), synthetic vs. field measurement, profiling workflow, frontend/backend/query patterns, `references/optimization-patterns.md`, `references/shared/performance-checklist.md`.
- **Evidence:** same MIT repo, 123,727 stars, actively pushed. Checklist-backed rather than generic advice.
- **Install:** copy `skills/performance-optimization/` → `~/.config/opencode/skills/performance-optimization/`
- **Runtime deps:** optional Node/npx for Lighthouse; Chrome DevTools for traces.
- **Why not `emilkowalski/skills` `fix-layout-shift`:** it is a strict subset (CLS only) of this skill and adds a Playwright-heavy video workflow. Keep one.

### 5. `semgrep`

> "Run Semgrep static analysis across a codebase, optionally using Semgrep Pro for cross-file taint analysis. Use when Semgrep or a static-analysis scan is requested; use security-review for a manual audit."

- **Gap:** the installed security stack (`security-review`, `differential-review`, `security-threat-model`, `insecure-defaults`, `sharp-edges`) is entirely LLM judgment. There is no deterministic scanner. A real SAST pass before shipping is a different job from reading a diff.
- **What is actually in it:** approval gate before scanning, `--metrics=off` on every command (telemetry leak prevention), parallel per-language scans when the host supports delegation, mandatory third-party rulesets (Trail of Bits, 0xdea, Decurity), Semgrep Pro detection, SARIF merge via `merge_sarif.py`, plus `rulesets.md`, `scan-modes.md`, `scan-workflow.md`.
- **Evidence:** `waybarrios/opencode-power-pack`, MIT, 562 stars, `pushed_at` 2026-11-30. Only 562 stars, but this is an existing trusted source (five of its skills are already installed) and its `UPSTREAMS.json` documents the `semgrep` skill's upstream as `vigolium/piolium` under MIT, with the license text bundled in `LICENSES/`. Provenance is auditable.
- **Install:** copy `skills/semgrep/` → `~/.config/opencode/skills/semgrep/`
- **Runtime deps:** Semgrep CLI (`pip install semgrep`; on Windows the official quickstart documents Python + PATH + UTF-8 mode), network for rulesets, Python for the SARIF merge helper. Optional Semgrep Pro.
- **Caveat:** the helper is invoked as `python3`; on native Windows use `python`. Not a blocker, just rename in the command.

### 6. `playwright-best-practices`

> "Use when writing Playwright tests, fixing flaky tests, debugging failures, implementing Page Object Model, configuring CI/CD, optimizing performance, mocking APIs, handling authentication or OAuth, testing accessibility (axe-core), file uploads/downloads, date/time mocking, WebSockets, geolocation, permissions, multi-tab/popup flows, mobile/responsive layouts, touch gestures, GraphQL, error handling, offline mode, multi-user collaboration, third-party services (payments, email verification), console error monitoring, global setup/teardown, test annotations..., project dependencies, security testing..., performance budgets..., iframes, component testing, canvas/WebGL, service workers/PWA, test coverage, i18n/localization, Electron apps, or browser extension testing."

- **Gap:** explicit — the advertised `playwright-best-practices` skill is not on disk. `webapp-testing` is a *do-it-now* browser toolkit (navigate, screenshot, read logs); it says nothing about building a maintainable suite, which is what client handoff requires.
- **What is actually in it:** 58 reference files organized by activity — `core/` (locators, fixtures, POM, global setup, tags), `debugging/flaky-tests.md`, `architecture/pom-vs-fixtures.md`, `infrastructure-ci-cd/` (GitHub Actions, GitLab, sharding, Docker), `testing-patterns/` (API, a11y, visual, security, i18n), `frameworks/` (React, Next.js, Vue, Angular).
- **Evidence:** `currents-dev/playwright-best-practices-skill`, MIT, `pushed_at` 2026-12-06, not archived, frontmatter `version: "1.2"`, `author: currents.dev`. Currents is a Playwright-CI vendor, so the material is domain-authoritative. **Honest flag: 453 stars is below the 1k bar** used for new third-party repos. It is included because the gap was already advertised in the user's own setup (so the need is established) and the content is vendor-maintained and unusually deep. If the 1k bar is treated as absolute, drop this to #10 and stop at nine picks.
- **Install:** copy repo-root `playwright-best-practices/` → `~/.config/opencode/skills/playwright-best-practices/`
- **Runtime deps:** Node + `@playwright/test` + browsers.

### 7. `api-and-interface-design`

> "Guides stable API and interface design. Use when designing APIs, module boundaries, or any public interface. Use when creating REST or GraphQL endpoints, defining type contracts between modules, or establishing boundaries between frontend and backend."

- **Gap:** explicit — API design and contract discipline. `api-guide-writer` documents an API after the fact; nothing helps decide its shape.
- **What is actually in it:** stable-interface principles, typed input/output schemas (Zod example), versioning and extension, Hyrum's Law and why contract tests are insufficient, database-schema-to-API-shape guidance, a pre-ship endpoint checklist.
- **Evidence:** same MIT repo, 123,727 stars, 395 lines of CI/CD sibling for comparison — these are substantial, not stubs.
- **Install:** copy `skills/api-and-interface-design/` → `~/.config/opencode/skills/api-and-interface-design/`
- **Runtime deps:** none.
- **Coverage limit:** it covers design and type contracts, not OpenAPI document generation or a contract-test runner. See §4.

### 8. `analytics`

> "When the user wants to set up or audit analytics, or asks whether a metric or number is calculated right, what to track, or how to name events: tracking plans, GA4, GTM, Mixpanel, PostHog, UTMs. Rate metrics divide matching closed windows, never full-period spend by partial-period results. For conversions in ad platforms, see conversion-tracking. For attribution or platforms that over-claim, see attribution. For tests, see ab-testing."

- **Gap:** explicit — analytics / product metrics. Client landing pages ship without measurement far too often, and the installed skills have no event-model or metric-math guidance.
- **What is actually in it:** tracking-plan construction, event naming, `references/event-library.md`, `references/ga4-implementation.md`, `references/gtm-implementation.md`, UTM rules, and the rate-metric window trap.
- **Evidence:** `coreyhaines31/marketingskills`, MIT, 65,365 stars, pushed 2026-12-09; per-skill `evals/evals.json` and references.
- **Install:** copy `skills/analytics/` → `~/.config/opencode/skills/analytics/`
- **Runtime deps:** none (guidance + implementation snippets). GA4/GTM access only when applying it.

### 9. `ci-cd-and-automation`

> "Automates CI/CD pipeline setup. Use when setting up or modifying build and deployment pipelines. Use when you need to automate quality gates, configure test runners in CI, or establish deployment strategies."

- **Gap:** explicit — Docker/CI/CD and deployment. `oss-debug-ci` debugs someone else's failing pipeline; nothing sets one up.
- **What is actually in it:** 395 lines: GitHub Actions configuration, quality gates (typecheck/lint/test), preview deployments per PR, deployment strategies, migration step (`npx prisma migrate deploy`), rollback, batch-size reasoning.
- **Evidence:** same MIT repo, 123,727 stars, pushed 2026-12-03.
- **Install:** copy `skills/ci-cd-and-automation/` → `~/.config/opencode/skills/ci-cd-and-automation/`
- **Runtime deps:** a GitHub-hosted repo; Actions minutes.
- **Coverage limit:** no Docker/container or Kubernetes content. See §4.

### 10. `deprecation-and-migration`

> "Manages deprecation and migration. Use when removing old systems, APIs, or features. Use when migrating users from one implementation to another. Use when migrating a database schema in production, such as renaming or dropping a column without downtime (expand/contract). Use when deciding whether to maintain or sunset existing code."

- **Gap:** explicit — database / schema migration review. No installed skill covers schema changes; this is the only credible coverage found.
- **What is actually in it:** a full expand → migrate → contract section with a worked column-rename example (add nullable column, deploy, dual-write, backfill, drop old column), plus deprecation and sunset decision criteria.
- **Evidence:** same MIT repo, 123,727 stars.
- **Install:** copy `skills/deprecation-and-migration/` → `~/.config/opencode/skills/deprecation-and-migration/`
- **Runtime deps:** none.
- **Coverage limit:** it is a migration-safety skill, not a SQL reviewer. See §4.

---

## 3. Considered and rejected

| Candidate | Source | Reason |
|-----------|--------|--------|
| `implement`, `implement-spec`, `tdd` | mattpocock/skills | Duplicates installed `executing-plans` + `test-driven-development`; `implement` literally chains the same TDD and review steps. |
| `diagnosing-bugs` | mattpocock/skills | Duplicates installed `systematic-debugging` (same diagnosis loop, different prose). |
| `handoff`, `claude-handoff` | mattpocock/skills | Conversation compaction — the banned "context compression" class. |
| `wait-what`, `teach`, `retro`, `ask-matt` | mattpocock/skills | Low yield for this workflow; `ask-matt` is a router for a suite the user has not adopted. |
| `triage`, `wayfinder` | mattpocock/skills | Built for issue-tracker maintainers planning multi-session work; user contributes to OSS rather than triaging a backlog. |
| `wizard` | mattpocock/skills | Generates an interactive **bash** wizard; wrong shell for the Windows-first workflow. |
| `git-guardrails-claude-code` | mattpocock/skills | Claude Code hooks; does nothing in OpenCode. |
| `setup-pre-commit`, `setup-ts-deep-modules` | mattpocock/skills | Repo-setup chores, not recurring client work; the deep-modules one is also `in-progress`. |
| `loop-me`, `chief-of-staff`, `perfect-docs`, `writing-beats`, `writing-fragments`, `writing-shape`, `software-factory` | mattpocock/skills | Marked `in-progress` upstream; not stable enough to depend on. |
| `codebase-design`, `improve-codebase-architecture`, `prototype`, `writing-for-agents`, `to-questionnaire`, `grill-with-docs`, `migrate-to-shoehorn`, `scaffold-exercises` | mattpocock/skills | Useful but non-urgent; `prototype` is design-stack saturation, `codebase-design` overlaps `boring-engineering`, the rest are niche. |
| `code-quality` | waybarrios/opencode-power-pack | Duplicates `boring-engineering` + the repo-local `ai-operator-coding-standards`. |
| `code-reviewer`, `code-review` | waybarrios/opencode-power-pack | Duplicates installed `code-review` (mattpocock) and `requesting/receiving-code-review`. |
| `code-architect`, `feature-dev` | waybarrios/opencode-power-pack | Duplicates the installed superpowers lifecycle (`brainstorming` → `writing-plans` → `executing-plans`). |
| `code-explorer` | waybarrios/opencode-power-pack | Duplicates installed `oss-explore-repo` + `oss-learn-stack` for exactly the OSS-onboarding job. |
| `ai-slop` | waybarrios/opencode-power-pack | Duplicates installed `unslop` and `design-taste-frontend`'s built-in checker. |
| `humanizer` | waybarrios/opencode-power-pack | Narrow ES/EN rewrite; `copywriting` enforces the same anti-AI-tells rule while also producing copy. |
| `mcp-builder` | waybarrios/opencode-power-pack | No MCP-server work in this workflow; also duplicates anthropics' `mcp-builder`. |
| `design-patterns` | waybarrios/opencode-power-pack | Abstraction-boundary advice overlaps `boring-engineering`; low marginal value. |
| `codeql` | waybarrios/opencode-power-pack | Heavier setup than Semgrep for the same first-pass job; one SAST tool is enough. |
| `sarif-parsing`, `fp-check`, `variant-analysis` | waybarrios/opencode-power-pack | Support utilities for a scanning practice; `semgrep` already ships `merge_sarif.py`. Revisit only if SAST becomes routine. |
| `supply-chain-risk-auditor` | waybarrios/opencode-power-pack | Overlaps `security-and-hardening` dependency-audit section and installed `insecure-defaults`; security stack is already saturated. |
| `vuln-report` | waybarrios/opencode-power-pack | Narrow disclosure-writing step; only pays off if the user starts filing advisories regularly. |
| `agents-md-improver` | waybarrios/opencode-power-pack | Maintenance chore; the user already maintains a global AGENTS.md deliberately. |
| Remaining 21 `addyosmani/agent-skills` skills | addyosmani/agent-skills | `security-and-hardening` (duplicates the 5-skill security stack), `documentation-and-adrs` (duplicates `domain-modeling` + `api-guide-writer`), `browser-testing-with-devtools` (needs chrome-devtools MCP; overlaps the Playwright pick), `code-simplification` (duplicates `boring-engineering`), `frontend-ui-engineering` (duplicates `frontend-design`), `test-driven-development` (installed), `code-review-and-quality` (installed), `git-workflow-and-versioning` (installed), `observability-and-instrumentation` (low frequency for client sites), `shipping-and-launch` (overlaps `ci-cd-and-automation`), and the spec/plan/interview/doubt/constraint/source-driven/idea-refine/incremental set (duplicates the superpowers lifecycle). |
| `skill-creator` | anthropics/skills | Duplicates installed `writing-skills`; the eval/benchmark extras do not justify a second skill-authoring skill. |
| `mcp-builder` | anthropics/skills | Same as above — no MCP work. |
| `doc-coauthoring` | anthropics/skills | **Unlicensed.** The skill directory contains only `SKILL.md`; the repo has no root LICENSE and this skill has no `LICENSE.txt`, unlike its siblings. Rejected on license grounds despite being a good fit for client docs. |
| `web-artifacts-builder` | anthropics/skills | Targets claude.ai HTML artifacts; duplicates installed `frontend-design` for real client repos. |
| `internal-comms`, `slack-gif-creator`, `algorithmic-art`, `academy-guide`, `discernment-nudge`, `claude-api` | anthropics/skills | No overlap with the user's work. |
| `slideshow` | heygen-com/hyperframes | Decks are already covered by the installed `pptx`; this is a heavier HTML-deck + CLI path for the same deliverable. |
| `style-sampling`, `figma`, `hyperframes-registry`, `remotion-to-hyperframes`, `reverse-any-video` | heygen-com/hyperframes | Video-production specializations; `hyperframes` + `media-use` already cover the occasional launch asset. |
| `review-animations`, `improve-animations`, `find-animation-opportunities`, `fix-layout-shift`, `apple-design`, `gestures`, `pick-ui-library`, `learn-taste`, `prototype` | emilkowalski/skills | High-craft but the design stack is saturated (`ui-animation`, `view-transitions`, `design-taste-frontend`, `unslop`, `impeccable`). `fix-layout-shift` is a CLS subset of `performance-optimization`. |
| `humanizer` | blader/humanizer | 78,710 stars, MIT, fresh — but a one-job rewrite tool already covered by `copywriting`'s anti-tell rules. |
| `archify`, `diagram-design` | tt-a1i/archify, cathrynlavery/diagram-design | Duplicates installed `drawio`. |
| `wshobson/agents` | wshobson/agents | 43k stars, MIT, but a 185-skill Claude plugin bundle with uneven per-skill depth; the specific jobs are better served by the focused picks. |
| `awesome-*` collections | VoltAgent, ComposioHQ, travisvn | Lists/registries, not installable skill sets; ComposioHQ's last push was 2026-09-18. |
| New superpowers skills | obra/superpowers | Re-checked: still exactly 15 `SKILL.md` files. Nothing new to adopt. |

---

## 4. Gaps with no good skill

- **i18n / localization.** Nothing credible. Top search hit was 75 stars; the rest were 0–8 stars, several unlicensed. The Playwright skill has an `i18n.md` reference for *testing* localized apps, but no skill covers message extraction, ICU/CLDR plurals, or translation workflow. Don't invent one.
- **Dedicated SQL / database review.** Nothing credible above the bar (best candidates 0–6 stars, one `NOASSERTION`). `deprecation-and-migration` covers production schema changes (expand/contract), but not query review, indexing, or schema design. This remains a real hole.
- **Docker / containerization.** No credible standalone skill found; searches returned skill *registries*, not Docker skills. `ci-cd-and-automation` covers GitHub Actions and deploy strategy but has no Docker content.
- **OpenAPI spec generation / contract testing.** `api-and-interface-design` teaches versioning, typed schemas and why contract tests aren't sufficient, but does not generate an OpenAPI document or run a contract-test suite. No credible standalone skill found.
- **Codebase onboarding for unfamiliar repos.** Not actually a gap: installed `oss-explore-repo` and `oss-learn-stack` already cover architecture mapping and stack learning. Adding `code-explorer` would be a duplicate.
- **Client decks.** Not a gap: `pptx` covers the client-standard deliverable. `hyperframes/slideshow` is an alternative medium, not missing capability.

---

## 5. Sources

Repo metadata (GitHub REST API, fetched 2026-12-09):

- https://api.github.com/repos/addyosmani/agent-skills
- https://api.github.com/repos/shadcn-ui/ui
- https://api.github.com/repos/coreyhaines31/marketingskills
- https://api.github.com/repos/currents-dev/playwright-best-practices-skill
- https://api.github.com/repos/waybarrios/opencode-power-pack
- https://api.github.com/repos/mattpocock/skills
- https://api.github.com/repos/anthropics/skills
- https://api.github.com/repos/heygen-com/hyperframes
- https://api.github.com/repos/obra/superpowers
- https://api.github.com/repos/emilkowalski/skills
- https://api.github.com/repos/blader/humanizer
- https://api.github.com/repos/wshobson/agents
- https://api.github.com/rate_limit

Skill contents and file verification (raw / clone):

- https://raw.githubusercontent.com/shadcn-ui/ui/main/skills/shadcn/SKILL.md
- https://api.github.com/repos/shadcn-ui/ui/contents/skills
- https://api.github.com/repos/shadcn-ui/ui/contents/skills/shadcn
- https://github.com/addyosmani/agent-skills (depth-1 clone; `skills/*/SKILL.md`)
- https://github.com/coreyhaines31/marketingskills (depth-1 clone)
- https://github.com/currents-dev/playwright-best-practices-skill (depth-1 clone)
- https://github.com/waybarrios/opencode-power-pack (depth-1 clone; `UPSTREAMS.json`, `LICENSES/`)
- https://github.com/mattpocock/skills (depth-1 clone; 40 `SKILL.md`)
- https://github.com/anthropics/skills (depth-1 clone; per-skill `LICENSE.txt`)
- https://github.com/heygen-com/hyperframes (depth-1 clone; `skills/`)
- https://github.com/obra/superpowers (depth-1 clone; 15 `SKILL.md`)
- https://github.com/emilkowalski/skills (depth-1 clone)
- https://api.github.com/repos/wshobson/agents/git/trees/main?recursive=1

Discovery searches:

- https://api.github.com/search/repositories?q=topic:agent-skills&sort=stars&order=desc
- https://api.github.com/search/repositories?q=topic:claude-skills&sort=stars&order=desc
- https://api.github.com/search/repositories?q=playwright+skills+in:name,description&sort=stars
- https://api.github.com/search/repositories?q=shadcn+skill+in:name,description&sort=stars
- https://api.github.com/search/repositories?q=i18n+localization+skill+in:name,description&sort=stars
- https://api.github.com/search/repositories?q=postgres+database+skill+agent+in:name,description&sort=stars
- https://api.github.com/search/repositories?q=docker+kubernetes+deployment+skill+agent+in:name,description&sort=stars

Runtime dependency check:

- https://semgrep.dev/docs/getting-started/quickstart (Windows install: Python + PATH + UTF-8 mode)
