# System catalogue (FILL THIS IN — drives functional and technical impact)

One row per application, service, database, batch job or external interface your team owns or touches.
Keep it current; stale entries produce wrong impact analysis.

| System | Type | What it does | Owning team | ADO repo | Key interfaces (in/out) | Notes |
|---|---|---|---|---|---|---|
| <e.g. Payments API> | Microservice | <Initiates domestic transfers> | <Payments squad> | <payments-api> | <In: Mobile BFF (REST). Out: Core banking (MQ)> | <PCI scope> |
| <e.g. Mobile BFF> | Backend-for-frontend | <Aggregates APIs for the mobile app> | <Digital channels> | <mobile-bff> | <In: Mobile app. Out: Payments API, Accounts API> | |
| <e.g. Core banking> | Vendor platform | <System of record for accounts> | <Core platform team> | n/a | <MQ, batch files> | Changes need vendor CR |
| <e.g. EOD reconciliation> | Batch job | <Nightly reconciliation> | <Ops engineering> | <recon-batch> | <In: core banking extract. Out: finance GL file> | Runs 01:00 |
| <e.g. Regulatory reporting> | Downstream consumer | <Monthly regulator returns> | <Reg reporting team> | <reg-reports> | <In: data warehouse> | |

## Channels
- <Internet banking, Mobile app, Branch, Contact centre, Partner APIs…>

## Downstream consumers and teams to notify
- <Data warehouse / MI, Finance, Fraud, Customer communications, Operations…>
