---
name: api-guide-writer
description: Create a user-facing API guide for a service or endpoint. Use whenever the user asks to document, write or update an API guide, endpoint documentation, service usage doc or "API Guide", including request/response signatures, cURL samples, validations and limitations. Make sure to use this skill even if the user just says "write the docs for this endpoint".
---

# API Guide Writer

Produce a single, compact, user-facing Markdown guide for an endpoint or service. The reader is a **consumer of the API**, not a maintainer.

## Step 0: Ask where to store it (mandatory, do this first)

Before writing anything, ask the user:

> "Which directory should I store the API guide in?"

Wait for the answer. Do not assume a path. If they already gave the directory in this conversation, reuse it without asking again.

## Step 1: Gather what you need

Read the relevant code, schemas and tests to understand the endpoint, but **do not leak implementation details** into the guide. If something needed (required fields, error formats, limits) is unclear, ask a short question rather than guessing.

## Step 2: Write the guide

**File name:** `<Service Name> - API Guide.md` (meaningful service name, e.g. `Login Automation - API Guide.md`). Save it in the directory the user gave.

**Rules**

- User-facing only: no backend internals, architecture, framework, library, or infra choices.
- Simple, compact, easy to scan; just enough detail to be the one-stop guide.
- Every example must be consistent with the real request/response contract.

**Structure (in this order)**

1. **Title and overview**: 2-4 sentences on what the endpoint does and when to use it. Add one **very simple** Mermaid diagram (3-6 nodes, high level, no internals):

    ````
    ```mermaid
    flowchart LR
        A[Client sends request] --> B[Service performs task]
        B --> C[Returns result]
    ```
    ````

2. **Endpoint**: method and path, plus content type and auth if applicable.

3. **Request**: a table of fields with columns `Field | Type | Required | Description`. Mark required vs optional clearly and include defaults and allowed values for optional fields.

4. **Response**: a table of response fields (`Field | Type | Description`), including the status codes used.

5. **Sample cURL**: one copy-paste-ready request.

6. **Sample responses**: one success example and at least one failure example (ideally one per distinct error category), as JSON with the HTTP status.

7. **Validations**: a table with `Validation | Condition | What the service returns` (status code and error message/body).

8. **Limitations**: bullet list of the current, deliberate scope limits stated plainly. Examples of the kind of thing to capture: single-page login form assumed; CAPTCHA is not supported because it cannot be solved by automation. List only limitations that actually apply, and confirm with the user if unsure.

## Step 3: Review before finishing

- Is anything backend-specific in there? Remove it.
- Do cURL, request table and sample responses agree with each other?
- Is the diagram truly simple? Cut it down if not.
- Can a new user succeed using only this document?

Tell the user the file path when done.
