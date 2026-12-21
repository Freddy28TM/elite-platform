---
title: Scope-First Passive Recon
status: draft
level: intermediate
time: 90 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/00-Project-Foundation/00-rules-of-engagement]
tools: [subfinder, amass, curl, jq]
lab-safe: yes
---

# Lesson 01: Scope-First Passive Recon

> After this lesson you can turn a program's policy into a machine-readable scope, enumerate an organisation's footprint from public sources without sending traffic to the target, and keep every result inside scope.

## 1. Concept

**Passive recon** gathers information from third parties (certificate logs, DNS aggregators, search engines, public code) **without touching the target's own servers**. It is low-risk and usually allowed even where active scanning is not — but the *results* still must be filtered to what's in scope.

**Scope** is the list of assets you are permitted to test, from the program policy. Everything you discover gets checked against it before you act.

## 2. Why it matters

- **Defender's view:** your real attack surface is larger than you think — forgotten subdomains, staging hosts, leaked keys in public repos. Passive recon is how both sides find them.
- **Attacker's view:** the quietest, safest phase. It's also where people go out of scope by testing a subdomain that merely *looks* related. Filter first.

## 3. Essential techniques

| Source | What it gives |
|--------|---------------|
| Certificate transparency (crt.sh) | Subdomains from issued TLS certs |
| Passive DNS / aggregators (subfinder, amass passive) | Known subdomains |
| Search engines / dorking | Exposed files, login pages, docs |
| Public code (GitHub) | Leaked keys, internal URLs (report, never use) |
| ASN / WHOIS | IP ranges owned by the org (confirm ownership before treating as in scope) |

## 4. Demonstration

*Use a domain you own or `example.com` (reserved for docs). Never point these at a real program outside its scope.* Record scope first:

```bash
# Turn policy into a checkable list (one host/wildcard per line)
cat > scope.in <<'LIST'
*.example.com
example.com
LIST
```

Passive subdomain enumeration (talks to aggregators, not the target):

```bash
subfinder -silent -d example.com | sort -u > subs.all
```

Filter to scope before anything else:

```bash
# keep only names that match an in-scope suffix
grep -E '(^|\.)example\.com$' subs.all | sort -u > subs.inscope
wc -l subs.all subs.inscope
```

Finding mindset: a host in `subs.all` but not `subs.inscope` is **out of scope** — you do not probe it, even passively beyond this point. The repo's `recon.sh` enforces this ordering for you.

## 5. Hands-on practice

1. Write a `scope.in` for a domain you own from its (imaginary) policy.
2. Run passive subdomain enumeration and save the raw list.
3. Filter to in-scope suffixes and diff the two lists; explain each exclusion.
4. Do one certificate-transparency lookup (crt.sh) by hand and compare with the tool.
5. Read `04-bug-bounty/scripts/recon.sh` and note where it refuses to proceed without a scope file.

## 6. Verification

- [ ] I have a scope file and a filtered, in-scope host list.
- [ ] I can justify why each excluded host is out of scope.
- [ ] I sent no traffic to the target's own servers in this lesson.

## 7. Check yourself

1. Why is passive recon usually allowed when active scanning is not?
2. A subdomain resolves to the org's IP but isn't listed in scope. Do you test it?
3. Why filter to scope *before* the next phase, not after?
4. You find an API key in a public repo. What do you do?

## 8. Ethics and safety note

"It looked related" is not scope. Only the program's written scope defines what you may touch. Leaked secrets you find are reported, never used — using them is unauthorised access. Some programs forbid even naming discovered assets publicly.

## 9. Documentation

Save `scope.in`, raw and filtered lists to the target's **local** recon folder (git-ignored). Commit teaching notes only:

```bash
git add -A && git commit -m "bugbounty: complete C.05 lesson 01 (passive recon)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| subfinder returns little | No API keys configured | Add free source keys; crt.sh still works by hand |
| Too many hosts | Includes out-of-scope | Tighten the suffix filter |

## Further reading

- The subfinder/amass docs; crt.sh; the program's own policy page

## Answers

1. It queries third parties, not the target, so it does not risk the target's service.
2. No — not without explicit scope coverage; resolving to their IP is not permission.
3. So you never act on an out-of-scope host by accident in a later, active phase.
4. Report it through the program's channel; do not test or use it.
