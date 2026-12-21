---
title: REST API Testing
status: draft
level: intermediate
time: 110 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/03-Core-Vulnerabilities/01-access-control-and-idor]
tools: [burpsuite, curl, jq]
lab-safe: yes
---

# Lesson 01: REST API Testing

> After this lesson you can map a REST API from its traffic, test object- and function-level authorization, and spot mass assignment, in your own lab.

## 1. Concept

A **REST API** exposes resources at URLs (`/api/users/42`, `/rest/basket/3`) and acts on them with HTTP **methods**: `GET` read, `POST` create, `PUT`/`PATCH` update, `DELETE` remove. The client is just one way to call it; you can call any endpoint directly.

Three API-specific failures:

| Name | Meaning |
|------|---------|
| **BOLA** (object-level) | The API returns/edits an object by id without checking it's yours — IDOR for APIs |
| **BFLA** (function-level) | A low-privilege user can call an admin-only function because only the UI hid it |
| **Mass assignment** | The API binds every JSON field you send to the object, so sending `"isAdmin":true` sets it |

## 2. Why it matters

- **Defender's view:** authorization must be checked per object and per function, server-side, for every route and method — not assumed from the UI. Bind only the fields you intend (allowlist), never the whole request body.
- **Attacker's view:** APIs expose the ids and verbs directly, so these bugs are everywhere and easy to probe. High impact means stop at proof.

## 3. Essential techniques

| Step | What you do |
|------|-------------|
| Map the API | Browse the app through Burp; collect every `/api` and `/rest` call |
| Find a spec | Try `/api-docs`, `/swagger.json`, `/openapi.json`, `/graphql` |
| Test methods | Send `PUT`/`DELETE`/`PATCH` to a `GET`-only resource |
| Test BOLA | Request another id with your own token |
| Test BFLA | Call an admin route as a normal user |
| Test mass assignment | Add fields like `role`, `isAdmin`, `price`, `verified` to a create/update body |

## 4. Demonstration

*Illustrative; local Juice Shop only.* Enumerate products (an unauthenticated read) and inspect the JSON shape:

```bash
curl -s http://127.0.0.1:3000/api/Products/1 | jq '{id,name,price}'
```

```text
{ "id": 1, "name": "Apple Juice (1000ml)", "price": 1.99 }
```

**Mass assignment probe** (lab only): when creating or updating an object you own, add a field the client never sends and see if it sticks:

```bash
curl -s -X POST http://127.0.0.1:3000/api/Feedbacks \
  -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' \
  -d '{"comment":"test","rating":5,"UserId":1}' | jq '.data | {id, UserId, rating}'
```

If a field you shouldn't control (like `UserId` or a rating outside the allowed range) is accepted, the API bound your whole body to the object. Finding sentence: *the server trusted every JSON field in the request and should have bound only an allowlist.*

**BFLA probe:** find an admin-only endpoint (e.g. one that lists all users) and call it with a normal user's token. A 200 instead of 403 is the finding.

## 5. Hands-on practice

1. Build a list of every API route Juice Shop uses, with method and whether it needs auth.
2. Pick an object you own and test BOLA on a neighbouring id.
3. Find an admin-only function and test BFLA with a normal token.
4. Test one create/update endpoint for mass assignment.
5. **Detection pairing:** read `07-blue-team/01-logging-fundamentals.md`. BOLA looks like one authenticated user requesting many sequential ids. Write the log fields and a threshold that would flag it.

## 6. Verification

- [ ] I mapped the API's routes and methods.
- [ ] I tested BOLA, BFLA, and mass assignment.
- [ ] Each finding has its one-sentence "server trusted ___" summary.
- [ ] I stopped at proof and altered no data I shouldn't.

## 7. Check yourself

1. How is BOLA different from BFLA?
2. Why is mass assignment a consequence of "bind the whole body"?
3. Why can you call an endpoint the UI never shows a button for?
4. Which HTTP method would you try to delete a resource the UI only lets you read?

## 8. Ethics and safety note

Sending `DELETE` or mass-assignment payloads to a real API can destroy or corrupt data. In the lab, anything goes; on a real program, prove with a read or a benign field on your own object and stop. Never enumerate real users' objects. Check whether the program allows automated API fuzzing.

## 9. Documentation

Save the route map and your probes to `Labs/04-rest/`. Commit:

```bash
git add -A && git commit -m "bugbounty: complete C.04 lesson 01 (rest api testing)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| 401 everywhere | Missing/expired token | Re-login, copy a fresh bearer token |
| Extra field ignored | Proper allowlist binding (good) | Document as not vulnerable |
| Can't find routes | They load lazily | Exercise every feature with Burp recording |

## Further reading

- OWASP API Security Top 10 (API1 BOLA, API5 BFLA, API6 mass assignment)
- PortSwigger Academy: API testing

## Answers

1. BOLA is per-object (another user's record); BFLA is per-function (an action above your privilege).
2. If the server assigns all incoming fields to the model, any field you add — including privileged ones — is written.
3. The endpoint exists on the server regardless of the UI; you call it directly with the right method and path.
4. `DELETE` (or sometimes a `POST`/`PUT` with a delete action), to test function/method-level authorization.
