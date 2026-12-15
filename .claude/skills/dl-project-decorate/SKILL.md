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
6. **Record, then edit.** For each project that changes, record the undo entry in the session, then call `edit-project` with `id` and `name` only.
7. **Verify each edit.** Check that the response's `name` matches what you sent and `status` is unchanged. If the status differs from the one you read, report it and do not change it back.
8. **Show the result for review.** After all edits, always list every project in the run, whether it changed or not. Use this format:

   | ID | Status | Original Name | Updated Name |
   |----|--------|---------------|--------------|

   Put the updated name in the Updated Name column when the project changed. For an unchanged project, put the ditto mark `〃` (U+3003) in the Updated Name column.

9. **Report** any failures, unchanged projects, status changes, and cancelled or deferred projects that need attention.

## Undo

Keep an undo record in this Claude session only. Do not write it to a file, database, or any other store, and do not carry it into later sessions.

Before each edit, record the project ID, original name, updated name, and status in the conversation. Record it before calling `edit-project`, so a failed edit still leaves the original name in the session.

When asked to undo, use the session's undo records from the most recent run. For each one, call `edit-project` with `id` and `name` set to the original name. Use the same verification and review table as above. Confirm the list with Michael before editing, because undo writes names too.

Undo works only while the same session is running. If the session has ended, say so and point Michael to the review table of the run he wants to reverse, which is in the session transcript.

## Errors

- `unavailable` or `not_writable`: report the project and continue with the rest. Do not retry, and do not search for the record elsewhere.
- Failed edit: the undo record is already in the session, so the original name is still available.
