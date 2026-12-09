---
name: readonly-audit
description: Run a read-only security, log, dependency and dead-code audit of a remote service or repository without changing the target. Use when auditing a production or shared host, when the user says "read-only", "do not change the server", "analyse logs without hanging it", or asks for a vulnerability and usage report with artifacts.
---

# Read-only audit

Target safety over speed. Nothing in this skill authorises a write, install, restart or config change on the audited system.

## Safety contract

- Read-only commands only: `cat`, `zcat`, `zgrep`, `awk`, `sort`, `uniq`, `find`, `stat`, `du`, `df`, `ss`, `docker ps/images/logs`, `journalctl --since`, `pip freeze`, `dpkg -l`.
- No `rm`, `mv`, `cp` to the target, no `sed -i`, no `tee`, no `docker exec` that writes, no `systemctl`, no `nginx -s reload`, no package manager.
- Do not install tools on the target. If a parser is needed, run it locally.
- Do not write to the target's `/tmp` unless a read command genuinely requires it; remove it immediately and report it. Prefer streaming.
- Do not change repo files. New artifacts go into a new directory; never edit existing reports.

## Credentials

- Collect passwords in a topmost GUI dialog (Tkinter `attributes("-topmost", True)`), mask input, keep in memory only.
- Never print, log, write to disk, or pass a password on a command line.
- Use `paramiko` in the same process as the prompt; clear references when done.
- If `sudo bash` is denied, prefix the actual binary with `sudo -S -p ''` and write the password to stdin. Do not assume passwordless sudo.
- Confirm the VPN or network path before connecting.

## Load guardrails

- Wrap log reads: `nice -n 19 ionice -c3 timeout Ns ...`.
- Size first: `du -sh`, `find -printf '%TY-%Tm-%Td %s %f\n'`, date range.
- Stream and aggregate: `zgrep`, `awk`, `sort | uniq -c`; never `cat` a large log over SSH.
- Cap stdout per command (16–32 KB). Return counts, top-N and samples, not raw lines.
- No follow modes: no `tail -f`, `docker logs -f`, `journalctl -f`.
- Sequential hosts; small reads before heavy reads.
- If volume is very large, compute per-day aggregates or a stated representative window; never silently extrapolate.
- Read stdout line by line and update progress as each file/day finishes.

## Progress and liveness

Keep a `progress.json` with:

- overall percent, ETA, status
- stages with weight, percent, done/total, unit, status, detail, items[]

A small topmost Tkinter window polls it every 1.5 s. It must be minimizable, resizable, expandable by clicking a stage, and show:

- overall and per-stage bars
- ETA and elapsed time
- current activity
- a live clock and spinner
- seconds since the last progress update, amber after 30 s, red after 120 s with "check the agent"

Update progress at least once per file/day, not only at stage boundaries. If the agent stalls, the age counter is the visible signal.

## Log analysis pattern

1. Inventory log files and sizes.
2. Sample 20–30 lines to learn the format.
3. Aggregate app logs per day: lines, error/warning counts, endpoint mentions.
4. Aggregate access logs by date, path, status and method.
5. Normalise dynamic segments (`UUID`, long hex, numeric IDs) before matching an endpoint inventory.
6. **Exclude the audit's own probe traffic** (known IP/date, `OPTIONS`, `HEAD`) or every route will look used.
7. Map observed paths to inventory route templates; keep unmapped paths separate as static/legacy/scanner.
8. State the real coverage window per source, and call "unused" a review flag, not dead code.

## Dependency and image review

- Manifest pins + resolved `pip freeze` / `dpkg -l` from the running container.
- Compare runtime to the tracked Dockerfile/base image; report drift.
- Query OSV per exact package/version; report fixed version.
- Flag unpinned packages, missing lock files, EOL runtimes (Node/Python), floating `latest` tags, and old browser images.
- Do not claim a full image CVE scan unless a scanner actually ran.

## Reporting

- Separate **priority** (Critical/High/Medium/Low) from **sensitivity** (Credentials/PII/Internal/Public).
- Club related findings into ticket-sized work packages; keep detailed IDs in the appendix.
- For each package: why it matters, evidence, fix, effort, owner/area.
- Add a "first 48 hours" list and a "what this did not cover" section.
- Use colour consistently: red Critical, orange High, amber Medium, blue Low. Never use colour as the only signal.
- Produce a self-contained HTML dashboard and a checkbox picker with local CSV/JSON export; no server write.

## Final checklist

- [ ] Target unchanged: repo `git status` clean, no server write, no service restart.
- [ ] Every credential kept in memory and cleared.
- [ ] Log coverage and exclusions stated.
- [ ] Probe/audit traffic excluded from usage.
- [ ] Every CVE has a fixed version or is marked unknown.
- [ ] Every "unused" route has a caveat about Socket.IO/direct calls.
- [ ] Artifacts live in a new directory and existing artifacts are untouched.
- [ ] Progress window is alive and shows a heartbeat.
