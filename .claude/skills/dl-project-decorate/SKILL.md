---
name: dl-project-decorate
description: Decorate Daylite project names with a status symbol so projects sort by status, and keep the pre-change names for undo. Use when the user says "dl-project-decorate", or asks to decorate, mark, or prefix Daylite projects by status, including "dl-project-decorate for every project on <company> company", "... on <person> contact", or "undo dl-project-decorate". Edits name only, shows every resulting name for human review.
---

# dl-project-decorate

Set a leading status symbol on Daylite project names. Change only the name. Never change the status.

## Scope

- Handles one or many projects per request. A request like "all on company XYZ" processes every matching project.
- Uses only the Daylite MCP tools from this repo.
- Edits `name` only. Never change status, dates, roles, notes, or keywords.
- Never delete, unlink, or create records.

## No arguments

If the skill is called with no target, ask:

`❓ Update project status for what projects?`

Read the reply and resolve it to candidate projects:

- Company: "all on XYZ corp" uses the company path in Step 1.
- Contact: "all on Jane Doe" uses the contact path in Step 1.
- Modified date: "modified today" uses `find-projects` with `modifyDateAfter` (and `modifyDateBefore` for a closed range).
- Name or ID: uses `find-projects` with `searchText`, or the ID directly.

If the reply matches nothing or is unclear, ask again. Do not guess.

Present the candidates as a table. The first row is always `a` for all of them. Number the projects next. The last row is always `n` for none. Do not show IDs.

| Pick | Status | Name                  |
|------|--------|-----------------------|
| a    |        | **update ALL**        |
| 1    | new    | Daylite iCal bug      |
| 2    | done   | ✓ Upgrade to Daylite5 |
| n    |        | **update NONE**       |

Wait for a choice: `a`, `n`, a number, or a comma-separated list such as `1,3`. Only the chosen projects go on to Step 2. `n` cancels the run with no edits and no undo records.

## Conventions

Prefix = the symbol, then one space, placed before the name.

| Status     | Prefix | Unicode name             | Code point |
|------------|--------|--------------------------|------------|
| new        | none   | none, letters sort first | none       |
| inProgress | `!`    | EXCLAMATION MARK         | U+0021     |
| deferred   | `}`    | RIGHT CURLY BRACKET      | U+007D     |
| done       | `✓`    | CHECK MARK               | U+2713     |
| abandoned  | `⊘`    | CIRCLED DIVISION SLASH   | U+2298     |
| cancelled  | `✗`    | BALLOT X                 | U+2717     |

Why: Daylite sorts by name, and each prefix's character value places its group at the top or bottom.

## Steps

1. **Resolve the targets.** Use the Daylite MCP tools.
   - Project name or ID: `find-projects` with `searchText` and `fields: ["name", "status"]`.
   - "all on XYZ company": `find-companies` with `searchText`, then `get-company` with `fields: ["projectRoles"]`. Take the project IDs from the roles.
   - "all on Jane Doe contact": `find-people`, then read that person's project roles. Check the `fields` options on `get-person` before relying on them.
2. **Read each target's original name and status.** Keep the original name exactly as Daylite returns it.
3. **Strip leading characters.** Remove every character before the first alphanumeric character (a letter or a digit). Keep that character and everything after it. Leave the rest of the name unchanged.
4. **Build the updated name** as the status prefix from the table, one space, then the stripped name. For `new`, the updated name is the stripped name.
5. **Skip unchanged projects.** If the updated name equals the original name, the project is unchanged. Do not edit it.
6. **Confirm large runs.** If more than 10 projects were selected, apply the Large runs rule before any edit.
7. **Record, then edit.** For each project that changes, record the undo entry in the session, then call `edit-project` with `id` and `name` only.
8. **Verify each edit.** Check that the response's `name` matches what you sent and `status` is unchanged. If the status differs from the one you read, report it and do not change it back.
9. **Show the result for review.** After all edits, always list every project in the run, whether it changed or not. Use this format:

   | ID | Status | Original Name | Updated Name |
   |----|--------|---------------|--------------|

   Put the updated name in the Updated Name column when the project changed. For an unchanged project, put a double quote `"` in the Updated Name column.

   Sort the rows alphabetically (by Unicode code point, ASCII first) on the name Daylite will display: the updated name when the project changed, otherwise the original name. Sort on the full name, not on the status. This is the order Michael will see in Daylite, so the review table matches it.

10. **Summarize and report.** Above the review table, show three counts:

    ```text
    Updated: <N>
    Preserved: <N>
    Total processed: <N>
    ```

    Updated counts projects whose name changed. Preserved counts projects left unchanged. Total processed counts every project selected in the run.

    Then report any failures, status changes, and cancelled or deferred projects that need attention.

## Large runs

When more than 10 projects are selected, ask before any edit:

`Update N projects? y/N`

Proceed only on a positive answer: `y` or `yes`, in any case. Any other reply, including an empty one, cancels the run. Cancel with no edits and no undo records.

## Undo

Keep an undo record in this Claude session only. Do not write it to a file, database, or any other store, and do not carry it into later sessions.

Before each edit, record the project ID, original name, updated name, and status in the conversation. Record it before calling `edit-project`, so a failed edit still leaves the original name in the session.

When asked to undo, use the session's undo records from the most recent run. For each one, call `edit-project` with `id` and `name` set to the original name. Use the same verification and review table as above. Confirm the list with Michael before editing, because undo writes names too.

Undo works only while the same session is running. If the session has ended, say so and point Michael to the review table of the run he wants to reverse, which is in the session transcript.

## Errors

- `unavailable` or `not_writable`: report the project and continue with the rest. Do not retry, and do not search for the record elsewhere.
- Failed edit: the undo record is already in the session, so the original name is still available.
