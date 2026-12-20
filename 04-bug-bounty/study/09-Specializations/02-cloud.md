---
title: Cloud Security Testing
status: draft
level: advanced
time: 120 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/03-Core-Vulnerabilities/05-ssrf]
tools: [aws-cli, scoutsuite, prowler]
lab-safe: yes
---

# Lesson 01: Cloud Security Testing

> After this lesson you can find common cloud misconfigurations in an account you own, and understand how SSRF and metadata abuse turn into cloud compromise.

## 1. Concept

Cloud bugs are mostly **misconfiguration**: a storage bucket left public, over-broad IAM permissions, an exposed metadata service, a secret in an environment variable. The provider secures the infrastructure; the customer must configure it safely (the **shared responsibility model**).

The highest-impact chain you already met: **SSRF → metadata service → temporary credentials → the account.** That is why SSRF (Stage 3 lesson 05) is rated so highly for cloud-hosted targets.

## 2. Why it matters

- **Defender's view:** most cloud breaches are a public bucket or an over-permissioned role, not a clever exploit. Least privilege and blocking metadata access (IMDSv2) prevent the common chains.
- **Attacker's view:** misconfigurations are everywhere, but cloud testing is tightly scoped — you may only touch accounts the program explicitly authorises.

## 3. Essential tools

| Tool | Job |
|------|-----|
| `aws-cli` | Query your own account's resources |
| ScoutSuite | Multi-cloud misconfiguration audit |
| Prowler | AWS security checks (CIS benchmark) |

## 4. Demonstration

*Only ever against your own cloud account.* A read-only posture scan of an account you own:

```bash
aws sts get-caller-identity                 # confirm which account you're in
aws s3 ls                                    # buckets you can see
# public-access check on a bucket you own:
aws s3api get-public-access-block --bucket your-bucket-name
```

A broader audit (your account, read-only credentials):

```bash
prowler aws -S -M csv      # runs CIS checks, writes a report
```

Read results as a hardening to-do list. The SSRF-to-metadata chain from Stage 3 is what makes a bucket-reading role dangerous: if an app is SSRF-vulnerable and the instance allows IMDSv1, an attacker can read the role's credentials and then do everything that role can.

## 5. Hands-on practice

1. In your own cloud account, run `aws sts get-caller-identity` and list your resources.
2. Check one bucket's public-access settings and fix them if open.
3. Run ScoutSuite or Prowler read-only and triage the top three findings.
4. Explain the SSRF→metadata→credentials chain in your own words, and how IMDSv2 breaks it.
5. **Detection pairing:** cloud providers log API calls (e.g. CloudTrail). Relate this to the baseline idea in `02-linux/rhcsa-study/18-security-application/lessons/part-01-hardening-and-baselines.md`.

## 6. Verification

- [ ] I audited an account I own, read-only.
- [ ] I can describe the SSRF-to-cloud-takeover chain and its fix.
- [ ] I fixed or noted one real misconfiguration.

## 7. Check yourself

1. What does the shared responsibility model mean for finding bugs?
2. How does SSRF become cloud account compromise?
3. What does IMDSv2 change, and why does it help?
4. Why is cloud testing especially scope-sensitive?

## 8. Ethics and safety note

Scanning cloud accounts you don't own is unauthorised access, even "read-only". Bug bounty cloud testing is limited to assets and accounts the program names, and providers have their own testing policies. Practise on your own account. Never touch another tenant's resources.

## 9. Documentation

Save audit reports to `Labs/09-cloud/` (local; they list weaknesses). Commit notes only:

```bash
git add -A && git commit -m "bugbounty: complete C.09 lesson 02 (cloud)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `AccessDenied` everywhere | Credentials lack read perms | Use a read-only audit role in your own account |
| Tool rate-limited | Large account | Scope the scan to one region/service |

## Further reading

- Provider shared-responsibility docs; CIS cloud benchmarks; ScoutSuite/Prowler docs; `hackingthe.cloud`

## Answers

1. You can only test the customer-configured layer (IAM, storage, app), not the provider's infrastructure.
2. SSRF reaches the metadata endpoint, which returns the instance role's temporary credentials, which the attacker then uses.
3. IMDSv2 requires a session token obtained via a PUT the SSRF usually can't make, blocking the naive credential read.
4. Cloud resources may be multi-tenant and are governed by both the program's and the provider's policies.
