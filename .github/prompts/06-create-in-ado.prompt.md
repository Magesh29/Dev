---
agent: agent
description: After team review, prepare the work items, dry-run creating them in Azure DevOps Server under the Epic, then build the PO walkthrough pack
---

Epic ID: ${input:epicId:Azure DevOps Epic ID}

## Gate check (stop if it fails)
1. Read `output/EPIC-${input:epicId}/05-review.md`. It must contain the line `Verdict: Ready for PO review`. If it says `Verdict: Needs rework` or has no verdict, stop and list the top issues.

## Build the work-item file
2. Read `output/EPIC-${input:epicId}/02-user-stories.md`, `output/EPIC-${input:epicId}/04-technical-impact.md`, `scripts/ado-config.json` and `context/team-standards.md`.
3. Create or update `output/EPIC-${input:epicId}/ado-workitems.json` using exactly this structure:

```json
{
  "epicId": 48213,
  "features": [
    {
      "localId": "F1",
      "adoId": null,
      "title": "F1 - Feature title",
      "description": "<p>Business value and feature acceptance as simple HTML</p>",
      "priority": 2,
      "tags": "AI-Generated; Pending-PO-Approval",
      "stories": [
        {
          "localId": "F1-S1",
          "adoId": null,
          "title": "F1-S1 - Short story title",
          "description": "<p><b>As a</b> ...<br><b>I want</b> ...<br><b>so that</b> ...</p><p><b>Dependencies:</b> ...</p><p><b>Notes:</b> ...</p><p><b>Technical impact:</b><br>Components: ...<br>Tables: ...<br>Stored procedures: ...</p>",
          "acceptanceCriteria": "<p><b>Scenario 1:</b> ...<br>Given ...<br>When ...<br>Then ...</p><p><b>Non-functional:</b> ...</p>",
          "storyPoints": 3,
          "priority": 2,
          "tags": "AI-Generated; Pending-PO-Approval; <story tags>",
          "needsClarification": false
        }
      ]
    }
  ]
}
```

   Rules:
   - Copy story text faithfully from `02-user-stories.md`. Do not reword or add anything, except the **Technical impact** paragraph.
   - **Technical impact** paragraph: for that story only, list the impacted components, tables and stored procedures from `04-technical-impact.md`, marking inferred ones `(inferred)`. Write `None identified` where empty.
   - `adoId`: for Features that already exist in ADO (e.g. created by a BA), and for any item the stories file already shows an `ADO ID` for, use that ID; otherwise `null`. If the JSON file already exists, keep any `adoId` values already in it. Existing Features are not changed; new stories are placed under them.
   - `needsClarification`: `true` for stories tagged `Needs-Clarification`.
   - Only add `areaPath` / `iterationPath` on an item if it differs from the defaults in `scripts/ado-config.json`.

## Dry run
4. Run in the terminal: `powershell -NoProfile -File .\scripts\New-AdoWorkItems.ps1 -EpicId ${input:epicId}`
   This only shows the plan and creates nothing. Show me the plan table and totals.
5. **Do not run it with `-Execute` yourself.** Tell me to run this in the terminal myself:
   `powershell -NoProfile -File .\scripts\New-AdoWorkItems.ps1 -EpicId ${input:epicId} -Execute`
   (it will ask me to type `confirm`). Then wait.

## After creation (when I reply "done")
6. Read `output/EPIC-${input:epicId}/ado-workitems.json` and write each `adoId` into `02-user-stories.md` next to its heading, e.g. `### F1-S2 — Title  · ADO ID: 51234`. In the **Status** section set `Created in ADO` to today's date. Change nothing else.
7. Build the PO walkthrough pack `output/EPIC-${input:epicId}/07-po-walkthrough.md`, for me to send to the PO and walk through:
   - Epic ID and title, with its ADO link.
   - A table per Feature: `Story | ADO link | Summary (one line) | Points | Open questions`, using the links in `06-ado-created.md` (link format: `<collectionUrl>/<project>/_workitems/edit/<id>`).
   - **Functional impact highlights** from `03-functional-impact.md`: top customer, operations, regulatory and downstream-team impacts (max 8 bullets).
   - **Technical impact highlights** from `04-technical-impact.md`: number of components, tables and stored procedures impacted, the high-rated items, and any data migration.
   - **Decisions needed from the PO**: all open questions and assumptions.
   - A short draft message I can send to the PO with the links.
8. Summarise in chat: totals created, anything skipped and why, and the path to the walkthrough pack.
