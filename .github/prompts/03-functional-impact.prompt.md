---
agent: agent
description: Produce the functional impact analysis for an Epic and its generated user stories
---

Epic ID: ${input:epicId:Azure DevOps Epic ID}

1. Read `requirements/EPIC-${input:epicId}.md`, `output/EPIC-${input:epicId}/02-user-stories.md`, `context/system-catalogue.md`, `context/team-standards.md` and `templates/functional-impact-template.md`.
2. Fill in every section of the template. For each impact give: what changes, who or what is affected, stories that cause it (IDs), rating High/Medium/Low and a one-line reason.
3. Use `context/system-catalogue.md` to name the owning team for every affected system or downstream consumer.
4. Call out explicitly:
   - Customer-facing changes and whether customer communication is needed
   - Operations and back-office process changes, including training needs
   - Regulatory, audit and reporting implications
   - Teams that must be engaged, and what they must do
5. If something cannot be determined from the inputs, list it under **Gaps** instead of guessing.

Write the result to `output/EPIC-${input:epicId}/03-functional-impact.md`.
