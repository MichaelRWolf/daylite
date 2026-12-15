---
name: dl-opportunity-new-or-update
description: Find one Daylite opportunity from freeform text, or create it, then add what is missing from a prompt, named files, and URLs. startDate comes from the given date. Use when the user says "new opportunity" or "update opportunity", or invokes /dl-opportunity-new-or-update with a name and optional date and sources.
---

# dl-opportunity-new-or-update

Starts with the `dl-find-or-create` pattern for one opportunity. Then adds what is missing. Existing fields are never changed. Use it for the few opportunities Michael creates by hand, and for adding files to existing ones.

## Scope

- Invocation: `/dl-opportunity-new-or-update <freeform name> [date YYYY-MM-DD] [folder or file paths] [prompt text]`. Every part after the name is optional.
- Works on one opportunity per run.
- Uses only the Daylite MCP tools, from this repo, per `CLAUDE.md`. Vocabulary follows `GLOSSARY.md`: record, person record, note record, link. Say "person record," not "contact."
- Add only. Never change an existing field, and never remove a link or role.
- Shows a plan and waits for approval before any write.
- Back-dating is normal.

## Step 0. Find or create the opportunity

1. Search with `find-opportunities`, `searchText` set to the freeform name. Show the candidates as a numbered list with state and start date. Add a last choice: "create new."
2. You can pick one candidate or several. Several picks mean several opportunities, and the run stops until you narrow it to one. The rest of the run uses that one.
3. Zero candidates: offer to create. Show a cleaned name built from your text, and wait for your confirmation.
4. Exact name matches are picked without asking. Substrings never count as exact, per `GLOSSARY.md`.

Creating a new opportunity uses these defaults:

- `state`: `open`.
- `startDate`: the given date. If none is given, the earliest file time. If there are no files, today.
- `details`: a short summary of location, duration, and recruiter. The full prompt text goes into a note (Step 1).

## Step 1. Gather the information

- **Prompt.** Free text. Optional keys on their own lines are read as fields: `startDate:`, `company:`, `contact:`, `url:`. Other text is kept as a note titled `Prompt`.
- **Folder.** Git-tracked files only. Untracked files are listed as numbered candidates for you to choose. Skip editor backups (`*~`) and ignored files.
- **Files.** Each named file is read with the Read tool. Record its path and modification time with `stat -f %Sm -t %Y-%m-%dT%H:%M:%S%z <file>`.
- **URLs.** Record each as an artifact link. Read the page only when asked. Skip pages that need sign-in, and say so.
- **Companies and person records.** Taken from the prompt and the files. Each is found first. Create only with no exact match. Ask about near matches.

### Artifact notes

- One note per file, titled with the file name.
- If the file's repo has a GitHub `origin`, build `https://github.com/<owner>/<repo>/blob/<branch>/<path from repo root>`. Use `git rev-parse --abbrev-ref HEAD` for the branch. Never invent a URL. Files without one get the path only.
- `details`: the path line, then the URL line if there is one.
- `createDate`: the file's modification time.

### Tasks

- Prompt text: no tasks.
- Checkbox or TODO lines in files (`- [ ]`, `- [x]`, `TODO`): open tasks with no dates. Checked boxes stay `open` unless you ask to infer state.
- Other actions the files imply: a numbered list, 1..N, with one line of reason each. Nothing is created until you pick.

## Step 2. Plan and approve

Show every planned write before making any:

- Opportunity: new, or existing with its name.
- Companies, person records, and roles to add, including `create-role` calls for existing records.
- Notes, each with its title, date, and whether it has a URL.
- Tasks: checkbox items, and numbered candidates for you to pick.
- Dates: each date that will be set, and where it came from.
- Conflicts: a startDate that differs from the one given, and near matches.

Wait for approval: `yes`, a list of numbers for the candidates, or edits. Stop on anything else.

## Step 3. Apply

Order matters for new records. Roles go on at create when the opportunity is new, and with `create-role` when it already exists.

1. Companies with no exact match: `create-company`.
2. Person records with no exact match: `create-person`, with `companyRoles` when the company is known.
3. Opportunity:
   - New: `create-opportunity` with `companyRoles` and `contactRoles` for every record involved.
   - Existing: `create-role` for each missing company role and person role, with `opportunityID` set. Leave out `roleType` unless you pick one. Use `find-role-types` only when you ask for a role type.
4. Notes: `create-note` for each planned note, then link it to the opportunity with `link-daylite-records` (`sourceType: note`, `destinationType: opportunity`).
5. Tasks: `create-daylite-task` with `status: open` and no dates. Link each to the opportunity, its person records, and its artifact note with `edit-daylite-task`.

Existing-record rules:

- Exact title matches for notes and tasks are skipped, not duplicated. For artifact notes, a matching path in `details` also counts.
- Nothing is edited on an existing record. A startDate that differs from the given date is reported, not changed.

Save each returned ID. Creates are not retry-safe. If a result is lost, find the record before retrying.

## Step 4. Verify

Read back with explicit fields:

- Opportunity: `find-opportunities`, `nameContains`, fields `name, state, startDate, details, companyRoles, contactRoles, notes, tasks`.
- Each person record and company: fields `firstName, lastName, companyRoles, opportunityRoles` and `name, contactRoles, opportunityRoles`.
- Each note: fields `title, details, createDate, opportunities, tasks`.
- Each task: fields `title, status, dueDate, completeDate, opportunities, people, notes`.

Check every name, role, link, and date against the approved plan. Report any mismatch.

## Hard rules

- Plan first. No write before approval.
- Add only. Never edit existing fields. Never remove a link or role.
- Roles on a new opportunity: at create. On an existing one: `create-role`. Allowed pairs: person-opportunity and company-opportunity.
- Find before create. Exact match reuses. Near match asks. Substrings never count as exact.
- Enum values only. "new" maps to `open`.
- No task `status` other than `open`, and no `dueDate` or `completeDate`, unless told to or asked to infer state.
- Artifact notes always link to the opportunity.
- No delete, no unlink. Michael fixes wrong links in Daylite.
- If a call fails or returns something unexpected, show the output and stop.

## Report

```text
## ✅ OPPORTUNITY <id> <created | updated>

Links:
- <name> (opportunity <id>): <created | found>, verified
- 🏢 <Company> (company <id>): companyRole, <found | created | role added>
- 👤 <Name> (person <id>): contactRole, <found | created | role added>
- 📝 <Note title> (note <id>): linked to opportunity, verified
- ☑️ <Task title> (task <id>): status open, linked, verified

Skipped (already present): <items>
Conflicts: <startDate differences, near matches>
Dates set: <each date, and its source>
Awaiting choice: <numbered candidate tasks, if any>
Path only, no URL: <files, if any>
Check in Daylite: <anything Michael should check or edit>
```
