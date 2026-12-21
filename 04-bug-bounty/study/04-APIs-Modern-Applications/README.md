# Stage 4: APIs and Modern Applications

Track C.04. Modern apps are mostly a JavaScript front end talking to an **API**. The bugs are the same classes as Stage 3, but you test them against JSON endpoints, REST routes, and GraphQL instead of HTML forms.

**Before you start:** Stage 3 (core vulnerabilities). Practise on your local Juice Shop (which is API-driven) and PortSwigger's API labs.

| # | Lesson | Focus | Detection pair |
|---|--------|-------|----------------|
| 01 | [REST API testing](01-rest-api-testing.md) | Methods, BOLA/BFLA, mass assignment | `07-blue-team/01-logging-fundamentals.md` |
| 02 | [GraphQL testing](02-graphql-testing.md) | Introspection, batching, authorization | `07-blue-team/02-network-detection.md` |

## Why APIs deserve their own stage

The OWASP **API Security Top 10** exists because APIs shift the rules: there is no page to hide a link on, object ids are everywhere, and the server often trusts fields the client "shouldn't" send. The headline items — **BOLA** (object-level authorization, i.e. IDOR for APIs) and **BFLA** (function-level authorization) — are access-control failures that dominate real API findings.

Keep everything local until Stage 8, and keep the Stage 3 habit: one sentence per finding naming what the server trusted.
