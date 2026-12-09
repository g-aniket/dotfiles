---
name: ai-operator-coding-standards
description: Coding standards for the AI_Operator repository. Use whenever writing, modifying, refactoring or reviewing code in AI_Operator, including new endpoints, services, helpers, logging, docstrings and comments. Make sure to apply this skill for any implementation task in this repo, even if the user does not mention standards or clean code.
---

# AI_Operator Coding Standards

Apply these rules to every piece of code written or changed in the AI_Operator repository. Before writing, skim 2-3 neighbouring modules to match existing naming, structure and logging conventions.

## 1. Clean, readable code

- Code should read like plain English: intention-revealing names, small functions, one responsibility each.
- Extract a helper when it removes duplication, hides noise, or gives a name to a non-obvious step.
- **Limit helper depth to 2 levels** (main function -> helper -> sub-helper at most). Do not wrap every line in a method; a helper that is called once and is only one line long is usually not worth it.
- Prefer early returns and guard clauses over deep nesting.
- No dead code, no commented-out code, no magic numbers (use named constants).
- Follow the repo's existing patterns and formatter/linter settings.

## 2. No ticket or process references

Never mention ticket IDs, user stories, "TDD", "test-driven", or similar process sections in code, comments, docstrings or log messages.

## 3. Logging and request table

- Use the module-level `logger` and match the style and levels used elsewhere in the repo (look at existing modules first).
- Log meaningful events: entry into a major operation, key decisions or branches, external calls (without secrets), outcomes, and failures with context. Use `logger.info` for normal flow, `logger.warning` for recoverable problems, `logger.error` / `logger.exception` for failures.
- Never log secrets, tokens, passwords or full sensitive payloads; mask them.
- Messages should be specific and searchable, e.g. `"Login attempt finished: url=%s, success=%s"`, not `"done"`.
- **Print the incoming request as a pretty table** at the start of request handling. Reuse the table helper or library already used in the repo (e.g. `tabulate` / `rich`) if there is one; otherwise add one small helper. Mask sensitive fields in the table.

## 4. Docstrings

Every public function/class gets a compact docstring covering **what it takes, what it does, what it returns** (and raises, if relevant). Keep it to a few lines.

```python
def build_request_table(payload: dict) -> str:
    """Format a request payload as a printable table.

    Args:
        payload: Request fields; sensitive values are masked.

    Returns:
        A multi-line table string ready for logging.
    """
```

## 5. Comments

- Code should be self-explanatory; add comments only where they help.
- A comment explains **why** (the purpose, constraint or trade-off), never **what** the next line does.

```python
# Bad:  increment retry counter
# Good: the site rate-limits rapid retries, so back off before the next attempt
```

## 6. Professional finish

- Type hints on signatures; consistent naming; imports ordered and unused ones removed.
- Handle errors explicitly with specific exceptions and clear messages; do not swallow exceptions silently.
- Keep functions short and files focused. Run the repo's formatter/linter if available before finishing.
- When done, briefly summarise what changed and anything the user should double-check.
