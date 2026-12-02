# Technical Impact Analysis — EPIC-<id>: <Epic title>

Generated: <date> · Status: DRAFT · Reviewer: <Tech Lead>
Repos analysed: <list> · Not analysed: <list>

## 1. Summary
<3–5 lines: systems touched, overall rating, biggest technical risk>

## 2. Impacted components
| Repo | Component (file / class / module) | Change type (New / Modify / Remove) | Stories | Rating | Evidence |
|---|---|---|---|---|---|
| <repo> | <path/ClassName.method> | Modify | F1-S2 | Medium | Found in code / [Inferred]: <reason> |

## 3. APIs and contracts
| API / endpoint / message | Change | Backward compatible? | Consumers affected |
|---|---|---|---|

## 4. Database impact
Database code found in: <repo/path, context/db-schema/, or "not available">
Full inventory also in `04-db-objects.csv`.

### 4.1 Tables
| Schema.Table | Columns affected | Change (New / Modify / Regression only / Remove) | CRUD | Accessed by (procs / components) | Stories | Other consumers | Migration / data fix needed? | Evidence |
|---|---|---|---|---|---|---|---|---|
| <dbo.Payment> | <Status, ApprovedBy (new)> | Modify | R/U | <usp_ApprovePayment; PaymentService.approve> | F1-S2 | <usp_DailyPaymentReport> | <Yes – default ApprovedBy for existing rows> | <db/Tables/Payment.sql> |

### 4.2 Stored procedures
| Schema.Procedure | Change | Called from (component / file) | Tables read | Tables written | Stories | Other callers | Evidence |
|---|---|---|---|---|---|---|---|
| <dbo.usp_ApprovePayment> | Modify | <PaymentRepository.cs: ApproveAsync> | <dbo.Payment, dbo.Limit> | <dbo.Payment, dbo.AuditLog> | F1-S2 | <none found> | <db/StoredProcedures/usp_ApprovePayment.sql> |

### 4.3 Other database objects
| Object | Type (view / function / trigger / index / job / reference data) | Change | Stories | Evidence |
|---|---|---|---|---|

### 4.4 Component → stored procedure → table trace
| Component | Stored procedure / query | Tables |
|---|---|---|

## 4A. Files and other data stores
| File / queue / cache / other store | Change | Migration needed? | Data volume / retention note |
|---|---|---|---|

## 5. Batch, scheduling and integrations
| Job / queue / file interface | Change | Upstream / downstream |
|---|---|---|

## 6. Configuration and feature flags
| Item | Change | Environments |
|---|---|---|

## 7. Security, access and audit
<Entitlements, authentication, logging, data masking changes>

## 8. Infrastructure and non-functional
<Capacity, performance, availability, monitoring and alerting changes>

## 9. Testing
| Area | Existing tests found | New tests needed | Regression scope |
|---|---|---|---|

## 10. Technical sub-tasks per story
### F1-S1
- [ ] <task>

## 11. Estimate check
| Story | Current points | Suggested | Reason from code |
|---|---|---|---|

## 12. Risks
| Risk | Rating | Mitigation |
|---|---|---|
