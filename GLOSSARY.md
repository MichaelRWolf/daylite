# Glossary

## Terms

- **DL**: Daylite, the CRM app (daylite.app). Used as a prefix in skill names such as `dl-kit-linkedin-message`.
- **LI**: LinkedIn.

## Preferred terms

Use the preferred term in SKILL.md text, prompts, and reports. The "Avoid" column lists terms that are wrong or ambiguous.

| Preferred               | Avoid                                   | Meaning                                                                                                                                                                                                       |
|-------------------------|-----------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| record                  | object                                  | A Daylite entity: person, note, project, task, opportunity. The Daylite MCP tools use "record".                                                                                                               |
| person record           | contact                                 | A Daylite person. "Contact" collides with Contacts.app, which the CLAUDE.md data source rule forbids.                                                                                                         |
| note record             | message, LI message                     | A Daylite note. "Message" means the text the user sent, not the record.                                                                                                                                       |
| message text            | message                                 | The text the user sent, stored verbatim as a note's `details`.                                                                                                                                                |
| KIT project             | KIT, Keep in touch                      | Project record 10028, named exactly "KIT". Substring matches on "KIT" also hit "KIT 4X via LinkedIn - 2024-07" (77024), so never match on a substring. "Keep in touch" is project 449007, a different record. |
| link                    | attach, add to, tag                     | Associate two records, for example a note record with a person record. Link tools only add links.                                                                                                             |
| unlink                  | remove link                             | Not available through the MCP. Only Michael can remove a link, in the Daylite GUI.                                                                                                                            |
| Daylite document        | database, DB                            | The open Daylite container of records that the MCP tools read and write.                                                                                                                                      |
| role                    | company link, person link               | An edge between two records, created with `create-role` or at create time, such as a company role or a contact role on an opportunity. Field names are `companyRoles`, `contactRoles`, `opportunityRoles`.    |
| company record          | organization, agency (as a record type) | A Daylite company. Use "agency" only as a role, not as a record type.                                                                                                                                         |
| opportunity information | opportunity details, JD, input          | Everything the skill gathers for one opportunity: prompt, files, URLs, and answers.                                                                                                                           |
| find or create          | lookup, upsert                          | Search for an exact match first, and create only if none exists.                                                                                                                                              |
| exact match             | match, same name                        | Equal names, ignoring case only. Substring matches are never exact.                                                                                                                                           |
| near match              | close match, similar                    | Shares words but isn't equal. The skill asks before creating anything.                                                                                                                                        |
| artifact note           | file note, attachment                   | A note record for one file, with its path and URL when it has one.                                                                                                                                            |
| artifact link           | URL, source link                        | The GitHub blob URL for a file, placed in an artifact note's `details`.                                                                                                                                       |
| root record             | parent, main record                     | The record a run is built around, usually the opportunity.                                                                                                                                                    |
| prompt note             | JD, job description                     | The note holding prompt text. The job-description note is a prompt note made from a pasted JD.                                                                                                                |
| add only                | update, sync                            | Only missing links, roles, notes, and tasks are added. No existing field changes.                                                                                                                             |
| open (status)           | new, to do                              | The default state for opportunities and tasks. "new" maps to `open`.                                                                                                                                          |
| plan                    | preview, dry run                        | The list of writes shown and approved before any write.                                                                                                                                                       |
