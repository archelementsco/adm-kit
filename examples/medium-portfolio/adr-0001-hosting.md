# ADR 0001: Host on a managed PaaS pair, with a written exit path

- status: accepted
- ADM phase: D
- requirements: CON-001
- principles: PRN-01, PRN-02

## Context

One person runs this. Run cost must stay under 25 dollars a month at 100 users. Enterprise fit does not matter yet.

## Decision

Use a managed frontend and functions host with a managed Postgres platform that also supplies auth, storage, and queues.

## Options considered

| Option | Pros | Cons | Cost | Fit |
| --- | --- | --- | --- | --- |
| Managed PaaS pair | Fastest to launch, free tiers, little to operate | Vendor coupling in auth and row level security | 0 to 45 dollars | PaaS adapter |
| Azure Functions, Azure SQL, Entra External ID | Familiar, enterprise grade | Higher floor cost, more to wire up | 40 to 90 dollars | Azure adapter |

## Consequences

Exit path: the database is plain Postgres and moves by dump and restore. Functions use standard HTTP handlers. Auth is the hard part to move, so user IDs are stored as our own UUIDs mapped to the provider identity.
