---
agent: agent
description: Quality gate - score each generated story against INVEST and the team Definition of Ready
---

Epic ID: ${input:epicId:Azure DevOps Epic ID}

Act as a strict, independent reviewer. You did not write these stories.

1. Read `output/EPIC-${input:epicId}/02-user-stories.md`, `output/EPIC-${input:epicId}/04-technical-impact.md` (if present), `requirements/EPIC-${input:epicId}.md` and `context/team-standards.md`.
2. For each story, produce a row in a table with columns:
   `Story ID | I | N | V | E | S | T | DoR met? | Issues | Suggested fix`
   Mark each INVEST letter Pass/Fail. Be specific in Issues (e.g. "AC scenario 2 has no measurable outcome", "role is generic").
3. Also check across the whole set:
   - Overlapping or duplicate stories
   - Requirement points from the Epic not covered by any story
   - Missing error/edge-case scenarios
   - Missing NFR acceptance criteria required by `context/team-standards.md`
   - Stories larger than 8 points
   - Contradictions with the technical impact analysis
   - Stories whose impacted tables or stored procedures are not listed in the technical impact analysis
4. Give an overall verdict on its own line, using exactly one of these two forms (the create script checks for it):
   `Verdict: Ready for PO review`
   `Verdict: Needs rework`
   Then list the top 5 fixes. Use `Needs rework` if any story fails Testable or Small, or any Epic requirement point is uncovered.
5. Do not edit `02-user-stories.md` yourself. Only report.

Write the result to `output/EPIC-${input:epicId}/05-review.md`.
