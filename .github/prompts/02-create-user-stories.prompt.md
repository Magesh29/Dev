---
agent: agent
description: Break a PO Epic into Features and INVEST user stories with Gherkin acceptance criteria
---

Epic ID: ${input:epicId:Azure DevOps Epic ID}

1. Read `requirements/EPIC-${input:epicId}.md` including the `## PO Answers` section, `output/EPIC-${input:epicId}/epic.json` (if present), `context/team-standards.md`, `context/system-catalogue.md` and `templates/user-story-template.md`.
2. If `output/EPIC-${input:epicId}/02-user-stories.md` already exists, update it in place and keep existing IDs and any `ADO ID` values.
3. **Existing Features:** if the Epic already has Features in ADO (listed under **Existing children** in the requirements file or `children` in `epic.json`), reuse them: give each a local ID (`F1`, `F2`…), record its `ADO ID`, and place the relevant new stories under it. Only propose new Features for scope that no existing Feature covers.
4. Break the Epic into Features (each a coherent, releasable slice of business value). Typically 2–6 Features in total.
5. Break each Feature into User Stories following `.github/copilot-instructions.md` and the template exactly:
   - Slice vertically (each story delivers working value end to end), not by technical layer.
   - Include stories for non-functional needs only where they cannot sit as acceptance criteria on a functional story.
   - Give each story a T-shirt size and a Story Points estimate, with a one-line reason.
   - Note dependencies between stories by ID.
6. Where a PO answer is missing, do not guess. Add the question under the story's **Open Questions** and tag it `Needs-Clarification`.
7. End the file with:
   - A **Traceability** table: each requirement point in the Epic → story IDs that cover it. Flag any requirement point with no story.
   - A **Suggested sequence** for delivery based on dependencies and risk.

Write the result to `output/EPIC-${input:epicId}/02-user-stories.md`.
