---
agent: agent
description: Read a PO Epic and list ambiguities and clarification questions before any stories are written
---

Epic ID: ${input:epicId:Azure DevOps Epic ID, e.g. 48213}

1. Read `requirements/EPIC-${input:epicId}.md`, `context/team-standards.md` and `context/system-catalogue.md`.
2. Summarise the Epic in 3–5 bullet points: business goal, target users, scope in, scope out.
3. Identify gaps under these headings. Only list real gaps; skip a heading if there are none.
   - Business rules and calculations not specified
   - Users, roles and access not specified
   - Channels affected (web, mobile, branch, API, back office)
   - Data: sources, retention, masking, reporting
   - Regulatory, compliance, audit expectations
   - Non-functional: volumes, performance, availability
   - Dependencies on other teams or systems
   - Out-of-scope boundaries that need confirming
   - Success measures
4. Write a numbered list of questions for the Product Owner, highest-impact first, each with one line on why it matters. Maximum 15.
5. List any assumptions you would make if the PO does not answer, so the PO can confirm or reject them.

Write the result to `output/EPIC-${input:epicId}/01-clarifications.md`.
Then append an empty `## PO Answers` section to the end of `requirements/EPIC-${input:epicId}.md` (only if it isn't already there), with one numbered placeholder per question, so answers can be pasted back.
