---
title: GraphQL Testing
status: draft
level: advanced
time: 100 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/04-APIs-Modern-Applications/01-rest-api-testing]
tools: [burpsuite, curl, jq]
lab-safe: yes
---

# Lesson 02: GraphQL Testing

> After this lesson you can read a GraphQL schema via introspection, write queries and mutations by hand, and test GraphQL for the same authorization flaws as REST, in your own lab.

## 1. Concept

**GraphQL** is a single endpoint (usually `/graphql`) where the client asks for exactly the fields it wants in one **query**, and changes data with a **mutation**. One endpoint, many operations — so per-operation and per-object authorization matters even more than in REST.

**Introspection** is GraphQL's built-in feature that describes its own schema. If it's enabled, you can download the entire API shape — every type, field, query, and mutation — which is a gift for testing (and often left on by mistake).

## 2. Why it matters

- **Defender's view:** authorization must be enforced in resolvers, per field and per object, not at a gateway. Disable introspection in production, limit query depth/complexity, and rate-limit, or a single request can be expensive or over-sharing.
- **Attacker's view:** introspection hands you the map; batching and aliases can multiply a single request into many (useful for brute force or amplification). Same stop-at-proof rule applies.

## 3. Essential techniques

| Step | What you do |
|------|-------------|
| Find the endpoint | `/graphql`, `/api/graphql`, `/v1/graphql` |
| Introspect | Send the introspection query; read types, queries, mutations |
| Hand-write ops | Build a query/mutation for a sensitive field |
| Test authorization | Request another user's object; call an admin mutation as a normal user |
| Test batching/aliases | Send many aliased operations in one request |
| Check depth limits | Nest a query deeply; is there a complexity guard? |

## 4. Demonstration

*Illustrative; use a GraphQL lab you own (PortSwigger has GraphQL labs; some Juice Shop versions expose GraphQL).* A minimal introspection probe:

```bash
curl -s http://127.0.0.1:3000/graphql \
  -H 'Content-Type: application/json' \
  -d '{"query":"{ __schema { queryType { name } types { name } } }"}' | jq '.data.__schema.queryType'
```

```text
{ "name": "Query" }
```

If types come back, introspection is enabled. From the schema you can write a real query:

```bash
curl -s http://127.0.0.1:3000/graphql \
  -H 'Content-Type: application/json' \
  -d '{"query":"query { user(id: 2) { email } }"}' | jq
```

If `user(id: 2)` returns an email while you are authenticated as user 1 (or not at all), the resolver skipped object-level authorization. Finding sentence: *the resolver trusted the id argument and should have checked the object belongs to the caller.*

**Batching** — many operations in one request, each aliased — can bypass naive rate limits:

```json
{ "query": "{ a: user(id:1){email} b: user(id:2){email} c: user(id:3){email} }" }
```

## 5. Hands-on practice

1. Confirm whether introspection is enabled on your lab's GraphQL endpoint.
2. From the schema, list the mutations and mark which look privileged.
3. Test one query for broken object-level authorization and one mutation for function-level authorization.
4. Send a batched/aliased request and note whether rate limiting treats it as one request or many.
5. **Detection pairing:** read `07-blue-team/02-network-detection.md`. A single POST to `/graphql` can hide many operations. Why is per-request counting a weak control, and what would you count instead?

## 6. Verification

- [ ] I retrieved the schema (or confirmed introspection is disabled).
- [ ] I hand-wrote a working query and a mutation.
- [ ] I tested object- and function-level authorization.
- [ ] I demonstrated batching behaviour.

## 7. Check yourself

1. What does introspection give an attacker, and why disable it in production?
2. Why does one GraphQL endpoint make authorization harder to get right than many REST routes?
3. How can aliased batching defeat a per-request rate limit?
4. Why can a deeply nested query be a denial-of-service risk?

## 8. Ethics and safety note

Batching and deep/nested queries can amplify load — effectively a mini denial-of-service — which is forbidden on real programs. Keep expensive or batched queries to your own lab. On a real target, prove introspection or an authorization gap with a single small query and stop; do not run amplification or brute-force batches.

## 9. Documentation

Save the schema excerpt and your test operations to `Labs/04-graphql/`. Commit:

```bash
git add -A && git commit -m "bugbounty: complete C.04 lesson 02 (graphql testing)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Introspection returns an error | Disabled (good) | Infer the schema from observed client queries |
| `400` on a query | Malformed GraphQL | Validate braces/field names; use Burp's GraphQL view |
| No `/graphql` endpoint | This app is REST-only | Skip; return to Stage 4 lesson 01 |

## Further reading

- PortSwigger Academy: GraphQL API vulnerabilities
- OWASP GraphQL Cheat Sheet

## Answers

1. The full API map (types, queries, mutations) to target; disabling it removes that free reconnaissance in production.
2. Every operation and field flows through one endpoint, so authorization must be enforced in each resolver rather than once per route.
3. Many aliased operations count as a single HTTP request, so a per-request limit is applied once while many operations execute.
4. Nested relationships can expand into a very large, costly resolution, consuming server resources from one request.
