---
agent: agent
description: Search the source code and database scripts in this workspace and produce a grounded technical impact analysis, including tables, stored procedures and impacted components
---

Epic ID: ${input:epicId:Azure DevOps Epic ID}

1. Read `output/EPIC-${input:epicId}/02-user-stories.md`, `output/EPIC-${input:epicId}/03-functional-impact.md` (if present), `context/system-catalogue.md` and `templates/technical-impact-template.md`.

## A. Impacted components
2. For each story, search the code repositories open in this workspace (use #codebase and file search) for the components that implement or will implement it:
   - Front-end screens and components
   - Controllers, endpoints and API contracts (OpenAPI/Swagger, WSDL)
   - Services, domain classes and business-rule logic
   - Batch jobs, schedulers, file interfaces, message queues/topics
   - Configuration, feature flags, environment properties
   - Authentication, authorisation, entitlements, audit logging
   - Existing automated tests that cover the area

## B. Database objects (tables and stored procedures)
3. Find the database code. Look in this order and say where you found it:
   - SQL/database projects in the workspace (`*.sql`, `*.sqlproj`, `Database/`, `db/`, `migrations/`, Flyway/Liquibase folders)
   - The folder `context/db-schema/` (scripted-out schema, if the team has added it)
   - Data-access code in the application repos (repositories/DAOs, ORM entity mappings, `EXEC`/`CALL` statements, `CommandType.StoredProcedure`, inline SQL)
4. Trace each impacted component down to the database:
   - Which **stored procedures** it calls, and from which file/method.
   - Which **tables** (and the columns relevant to the change) each procedure or query reads or writes. Open the procedure source to confirm; don't rely on its name.
   - Views, functions, triggers, indexes, SQL Agent / scheduled jobs and reference/lookup data involved.
5. For every database object, record: schema.name, object type, change needed (New / Modify / No change but regression-test / Remove), CRUD operations, which stories need it, which components use it, other known consumers found in the workspace (so the team sees what else could break), and the evidence (file path).
6. Also produce the same database inventory as `output/EPIC-${input:epicId}/04-db-objects.csv` with header:
   `Object,Type,Change,CRUD,Columns,Stories,Used by components,Other consumers,Evidence,Confidence`
   where Confidence is `Found in code` or `Inferred`.

## C. Write-up
7. Every finding must cite the repo and file path. Anything you did not find in code or schema but believe is affected must be labelled `[Inferred]` with the reason.
8. Fill in every section of the template, including change type, rating High/Medium/Low, story IDs, risk, data migration needs and regression-test areas.
9. Add **Technical sub-tasks** per story (short task titles a developer would create) and flag any story whose estimate looks wrong given what you found.
10. List repos or database code you expected to need but which are not available in the workspace under **Not analysed**, so the team knows the gaps.

Write the result to `output/EPIC-${input:epicId}/04-technical-impact.md` and `output/EPIC-${input:epicId}/04-db-objects.csv`.
