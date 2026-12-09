# dotfiles

My machine setups, one folder per tool or device. Each folder is self-contained: it explains what
it configures, carries whatever files that setup needs, and can be applied without reading the
others.

## Layout

| Folder | What it holds | Machines |
|---|---|---|
| `opencode-skills/` | Global OpenCode agent skills, the Karpathy `AGENTS.md` rules, and manifest-driven installers | Windows + Linux |

Planned siblings: `hyprland/` (Linux desktop behaviour), `umbriel/` (device config). Add a folder,
not a new repo, so every machine can be rebuilt from one place.

## Conventions

Every sibling folder follows the same shape, so an agent can be dropped into any of them:

```
<tool>/
  README.md      what it configures, what it needs
  INSTALL.md     steps written for an agent to execute
  install/       scripts, one per OS, when automation is warranted
  <payload>      the actual config/skills/whatever the tool consumes
```

Rules that keep this useful:

1. **`INSTALL.md` is the entry point.** "Read `<folder>/INSTALL.md` and set this up" must be enough.
2. **No secrets.** Tokens and keys stay in the OS keychain or a `*.local` file that is ignored.
3. **No machine-specific absolute paths** except where the tool demands them; state them plainly when
   they are unavoidable.
4. **Record what did not work.** A rejected package with its reason saves the next machine an hour.
5. **Idempotent installers.** Re-running must be safe and must never delete unmanaged files.

## Quick start on a new machine

```bash
git clone https://github.com/g-aniket/dotfiles.git
cd dotfiles
```

Then, in whichever agent is available:

> Read `opencode-skills/INSTALL.md` and set up that folder on this machine.

Repeat per folder as needed.
