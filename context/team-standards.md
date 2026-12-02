# Team standards (FILL THIS IN — Copilot reads it on every run)

## Azure DevOps settings
- Organisation: `<org>`  (the part after dev.azure.com/)
- Project: `<project>`
- Process template: Agile   <!-- change to Scrum if you use Product Backlog Items -->
- Default Area Path: `<Project>\<Team>`
- Default Iteration Path: `<Project>\Backlog`   <!-- stories are imported to the backlog, sprint planning assigns iterations -->
- Priority scale: 1 = Critical, 2 = High, 3 = Medium, 4 = Low
- Standard tags: `AI-Generated`, plus `<add your own, e.g. Regulatory, Mobile, API>`

## Definition of Ready (a story can enter a sprint only if…)
- [ ] Written in "As a / I want / so that" with a specific role
- [ ] At least 3 Given/When/Then scenarios incl. error and edge cases
- [ ] NFR acceptance criteria included where relevant (see below)
- [ ] Estimated, 8 points or fewer
- [ ] Dependencies identified and owners agreed
- [ ] No open questions
- [ ] PO has approved
- <add your own>

## Definition of Done
- <e.g. code reviewed, unit tests ≥ 80% coverage, security scan clean, deployed to SIT, PO accepted>

## Mandatory non-functional requirements (add as acceptance criteria where relevant)
- **Security / access:** role-based access; maker-checker for financial changes; <your rules>
- **Audit:** all create/update/delete actions logged with user, timestamp, before/after values
- **Data privacy:** PII masked in UI, logs and non-prod; <your data classification rules>
- **Performance:** <e.g. API p95 < 500 ms at N TPS>
- **Availability:** <e.g. 99.9% for customer-facing channels>
- **Accessibility:** <e.g. WCAG 2.1 AA for customer-facing screens>
- **Regulatory:** <e.g. RBI / local regulator reporting, record retention N years>

## Estimation guide
| Points | Meaning |
|---|---|
| 1 | Config/text change, no logic |
| 2 | Small change in one component |
| 3 | Change in one component with tests and edge cases |
| 5 | Change across 2–3 components or one new integration |
| 8 | Multiple components plus data change; consider splitting |
| 13 | Too big — must split |
