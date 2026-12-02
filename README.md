# User Story & Impact Analysis Automation Kit

Turns a Product Owner's **Epic in Azure DevOps** into:

1. Clarification questions for the PO
2. Features and User Stories (INVEST, Given/When/Then acceptance criteria)
3. Functional impact analysis
4. Technical impact analysis: impacted components, tables and stored procedures, grounded in your real source code
5. A quality review of the stories
6. The Features and Stories **created directly in Azure DevOps** under the original Epic, ready for your PO walkthrough
7. A PO walkthrough pack with all the story links and impact highlights

It runs entirely inside **VS Code + GitHub Copilot Chat (agent mode)**. It connects to your **on-premises Azure DevOps Server** through two small PowerShell scripts that call ADO's REST API using your Windows sign-in. No API keys, no PATs, nothing to install.

---

## Part A: One-time setup (about 30 minutes)

### Step 1: Create the repo in Azure DevOps

Create a new repo, e.g. `story-automation`. Copy this whole folder into it and push. Everyone in the team clones it.

```
story-automation/
├── .github/
│   ├── copilot-instructions.md        <- team rules Copilot always follows
│   └── prompts/                       <- the 7 slash commands
├── scripts/
│   ├── ado-config.json                <- your ADO Server URL, project, fields (fill this in)
│   ├── AdoCommon.ps1                  <- shared REST helpers
│   ├── Get-AdoEpic.ps1                <- reads an Epic (read-only)
│   └── New-AdoWorkItems.ps1           <- creates approved Features/Stories
├── context/
│   ├── db-schema/                     <- optional scripted-out DB schema
│   ├── system-catalogue.md            <- YOUR systems, owners, interfaces (fill this in)
│   └── team-standards.md              <- org/project, DoR, DoD, NFRs (fill this in)
├── templates/                         <- output formats
├── requirements/                      <- one file per Epic (input)
└── output/                            <- generated stories, impact, DB inventory, walkthrough pack
```

### Step 2: Fill in the two context files (the most important step)

The quality of the output depends almost entirely on these two files.

- `context/team-standards.md`: ADO organisation and project, area and iteration paths, Definition of Ready, Definition of Done, mandatory NFRs (security, audit, data privacy, performance).
- `context/system-catalogue.md`: every application, service, database, batch job, and external interface your team owns or touches, with the owning team and repo name.

### Step 3: Connect to Azure DevOps Server

1. Fill in `scripts/ado-config.json`:
   - `collectionUrl`: the address you see in the browser up to the collection name, e.g. `https://ado.yourbank.local/tfs/DefaultCollection` (or `https://ado.yourbank.local/DefaultCollection` on newer servers).
   - `project`: your ADO project name.
   - `apiVersion`: depends on your server version (check **Help → About** in ADO):

     | Azure DevOps Server | apiVersion |
     |---|---|
     | 2022 | `7.0` |
     | 2020 | `6.0` |
     | 2019 | `5.0` |

   - `workItemTypes` and `fields`: defaults suit the Agile process. For Scrum, change `story` to `Product Backlog Item` and `storyPoints` to `Microsoft.VSTS.Scheduling.Effort`.
   - `defaults`: your team's area path and the iteration new stories should land in (usually the backlog root).
2. Test the read-only connection in the VS Code terminal:
   `powershell -NoProfile -File .\scripts\Get-AdoEpic.ps1 -EpicId <any Epic ID>`
   It should print the Epic title and save `output/EPIC-<id>/epic.json`.

**If the test fails:**
- `401 Unauthorized`: your server may not accept Windows sign-in for API calls. In that case create a Personal Access Token in ADO (profile → Security → Personal access tokens, scope *Work Items: Read & write*, short expiry), then in the terminal run `$env:ADO_PAT = Read-Host -AsSecureString | ConvertFrom-SecureString -AsPlainText` (PowerShell 7) or `$env:ADO_PAT = '<token>'`. This sets it for that terminal session only; never save it in a file. Check your bank's policy on PATs first.
- **"running scripts is disabled on this system"**: your machine's execution policy blocks unsigned scripts. Ask your desktop/security team for the approved way to run local scripts; don't bypass the policy.
- **Certificate or connection errors**: check the `collectionUrl` opens in your browser from the same machine.

### Step 4: Do a safe first test of creating items

Before using it on a real Epic, ask your PO or ADO admin for a **test Epic** in a sandbox area. Run the whole flow end to end and check in ADO that the Features and Stories appear with the right fields, parent links, area and iteration. Then delete the test items yourself in ADO. The script never deletes anything.

### Step 5: Check Copilot prompt files

- In Settings, search `prompt files` and make sure **Chat: Prompt Files** is enabled.
- Type `/` in Copilot Chat. You should see `00-fetch-epic` to `06-create-in-ado`. If not, reload the window.

> Note: older VS Code builds use `mode: agent` in prompt-file headers; newer builds use `agent: agent`. If your prompts don't appear in the `/` menu, swap that one line in each prompt file.

### Step 6: Open the source code for the technical impact analysis

Clone the ADO repos the Epic is likely to touch into the same parent folder, **including the database repo** (SQL project or migration scripts) if you have one. Then **File → Add Folder to Workspace** so `story-automation` and the code repos sit in one multi-root workspace. Save it with **File → Save Workspace As…**.

If your tables and stored procedures are not in any repo, script out the schema into `context/db-schema/` (see the README in that folder). Without either, the table and stored-procedure lists can only be inferred from application code.

---

## Part B: Every time the PO gives you a new Epic

This follows your existing process (PO raises Epic → Features → User Stories → links sent to PO for walkthrough and approval). The kit does the BA drafting and the impact analysis; people still review, and the PO still approves in ADO.

| Step | What happens | Who / command |
|---|---|---|
| 1 | PO raises the requirement in ADO as an Epic | PO |
| 2 | Copilot fetches the Epic (and any Features a BA already created under it) and creates `requirements/EPIC-<id>.md` | `/00-fetch-epic` |
| 3 | Clarification questions are generated; send them to the PO and paste the answers into the `## PO Answers` section | `/01-clarify-requirement` |
| 4 | Features and User Stories are drafted (existing Features are reused) | `/02-create-user-stories` |
| 5 | Functional impact analysis | `/03-functional-impact` |
| 6 | Technical impact analysis: impacted components, **tables**, **stored procedures**, and the component → procedure → table trace (also saved as `04-db-objects.csv`) | `/04-technical-impact` |
| 7 | Quality gate; fix anything flagged until it says `Verdict: Ready for PO review` | `/05-review-stories` |
| 8 | BA and tech lead read the stories and both impact analyses and correct anything wrong | BA / Tech Lead |
| 9 | Copilot prepares the work items and runs a **dry run** showing exactly what will be created | `/06-create-in-ado` |
| 10 | **You** run the create command it gives you (`... New-AdoWorkItems.ps1 -EpicId <id> -Execute`) and type `confirm`. Features are created under the Epic and Stories under each Feature, tagged `Pending-PO-Approval` | terminal |
| 11 | Reply `done` in Copilot Chat. It records the ADO IDs and builds `07-po-walkthrough.md`: story links, impact highlights, open decisions and a draft message to the PO | `/06-create-in-ado` (continued) |
| 12 | Send the links to the PO and do the walkthrough | You |
| 13 | PO approves in ADO; remove the `Pending-PO-Approval` tag (or move the state per your team's convention). If the PO asks for changes, edit the stories directly in ADO | BA |

When a prompt asks for the Epic ID, type it (e.g. `48213`).

### What each story in ADO contains

- Title (`F1-S2 - …`), "As a / I want / so that" description, dependencies and notes
- Acceptance criteria (Given/When/Then, including error, edge and non-functional cases)
- A **Technical impact** paragraph: components, tables and stored procedures for that story
- Story points, priority, area and iteration path, tags `AI-Generated; Pending-PO-Approval`

### Safety built into steps 9–10

- Refuses to run unless `05-review.md` says `Verdict: Ready for PO review`.
- Copilot can only run the dry run. Creating requires **you** to run the command with `-Execute` and type `confirm`.
- Writes each new ADO ID into `ado-workitems.json` immediately after creating it, and skips any title that already exists under the same parent, so running it again never creates duplicates.
- Reuses Features that already exist under the Epic instead of duplicating them, and never changes them.
- If any create fails it stops at that item and reports the error; items already created keep their IDs, so you can fix the problem and re-run.
- Skips stories tagged `Needs-Clarification`.
- Never edits or deletes existing work items, including the Epic.

### Why steps 3, 7 and 8 matter

LLM-written stories look polished but fail acceptance checks more often than human-written ones. The clarify step removes ambiguity before generation, the review step catches weak stories, and the BA and tech-lead check makes sure only sound drafts reach the PO. Pay particular attention to the table and stored-procedure lists: anything marked `[Inferred]` was not found in code and must be confirmed.

---

## Part C: Rules of the road (banking environment)

- **Never paste customer data, production data, credentials or secrets** into requirement files or chat. `/00-fetch-epic` redacts personal data it finds, but check it.
- Everything stays on your ADO Server and in Copilot. The scripts talk only to the `collectionUrl` in `ado-config.json`.
- The PO owns and approves the stories; the tech lead owns the technical impact.
- Commit the `output/EPIC-<id>/` folder. Together with ADO history and `06-ado-created.md`, it's a full audit trail of what was generated, reviewed, created and approved.

---

## Part D: Later improvements (optional)

1. **Solution Intent lookup**: feed relevant solution-intent pages into `context/` so impact analysis also flags overlaps with other projects.
2. **Test cases**: add a `/07-test-cases` prompt that turns acceptance criteria into ADO test cases (extend the scripts with the Test Plans REST API).
3. **Technical sub-tasks**: extend `/06-create-in-ado` to create the Tasks from the technical impact analysis under each story.
4. **Direct Copilot tools**: if your bank later moves to Azure DevOps Services, or Microsoft confirms its MCP server supports your ADO Server version, the scripts can be replaced by MCP tools.
5. **Metrics**: query the `AI-Generated` tag to track how often stories are reworked or sent back, to show the time and quality gain.
