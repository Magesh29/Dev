---
agent: agent
description: Read the PO's Epic directly from Azure DevOps Server and create the requirements file for it
---

Epic ID: ${input:epicId:Azure DevOps Epic ID, e.g. 48213}

1. Run this in the terminal (read-only; it changes nothing in ADO):
   `powershell -NoProfile -File .\scripts\Get-AdoEpic.ps1 -EpicId ${input:epicId}`
   If it fails, show me the error and stop.
2. Read `output/EPIC-${input:epicId}/epic.json`.
3. Fill in `templates/epic-input-template.md` with the ID, title, Product Owner (assignedTo, else createdBy), priority, description and acceptance criteria. Convert HTML to plain Markdown. List the Epic's existing children (ID, type, title) under **Existing children** so they aren't duplicated.
4. Remove any customer names, account numbers or other personal data you find, replacing them with `[REDACTED]`, and tell me you did.
5. Save as `requirements/EPIC-${input:epicId}.md`. If the file already exists, update the ADO-sourced sections but keep the `## PO Answers` section unchanged.
