---
title: AD Fundamentals (Domains, Kerberos, LDAP)
status: draft
level: intermediate
time: 90 min
created: 2026-12-20
prerequisites: [01-recon/05-common-services]
tools: [nslookup, ldapsearch, kinit]
lab-safe: yes
---

# Lesson 07.01 — AD Fundamentals (Domains, Kerberos, LDAP)

> After this lesson you can explain what a domain, DC, and trust are, and describe how Kerberos authentication works well enough to understand the attacks that follow.

## 1. Concept

**Active Directory (AD)** is Microsoft's directory service: a central database of users, computers, and groups, managed by one or more **Domain Controllers (DCs)**. Members authenticate to the domain, not to each box. Authentication uses **Kerberos** (ticket-based); the directory is queried over **LDAP**.

Analogy: AD is a company's HR + security desk combined. The DC is the security desk. Kerberos tickets are time-stamped visitor badges: you prove who you are once, get a badge, and show that badge to each department instead of re-proving yourself.

New terms (→ `GLOSSARY.md`): **domain**, **DC**, **forest/trust**, **OU**, **TGT/TGS**, **KDC**, **SPN**, **SID/RID**, **NTLM vs Kerberos**.

## 2. Why it matters

- **Defender's view:** understanding Kerberos is required to read 4768/4769 logs, spot roasting, and tier your admin accounts.
- **Attacker's view:** every AD attack abuses a normal feature — SPNs (Kerberoast), pre-auth (AS-REP), ticket trust (Golden Ticket). You can't exploit what you don't understand.

## 3. Essential concepts / commands

| Thing | What it is / does |
|---------|--------------|
| **TGT** | Ticket-Granting Ticket — your "I logged in" badge, from the KDC (AS-REQ/REP) |
| **TGS** | Service ticket — a badge for one service, from the KDC (TGS-REQ/REP) |
| **SPN** | Service Principal Name — ties a service to an account (Kerberoast target) |
| `nslookup -type=SRV _ldap._tcp.dc._msdcs.<domain>` | Find the DC via DNS |
| `ldapsearch -x -H ldap://DC -b "dc=corp,dc=local"` | Query the directory (anon) |
| `nxc smb DC -u user -p pass` | Validate creds against the domain |
| `date` / NTP | Kerberos needs clocks within ~5 min |

## 4. Demonstration

**Kerberos in five steps** (memorize this — every attack hangs off it):

```text
1. AS-REQ : client → KDC  "I'm alice" (timestamp encrypted with alice's pw hash = pre-auth)
2. AS-REP : KDC → client  TGT (encrypted with krbtgt hash) + session key
3. TGS-REQ: client → KDC  "give me a ticket for service CIFS/fileserver" (presents TGT)
4. TGS-REP: KDC → client  TGS (encrypted with the SERVICE account's hash)
5. AP-REQ : client → service  presents TGS → access granted
```

Where the attacks plug in:

- Step 2 encrypted with `krbtgt` hash → steal that hash and you forge any TGT = **Golden Ticket** (07.06).
- Step 4 TGS encrypted with the *service account's* hash → request one and crack it offline = **Kerberoasting** (07.03).
- Step 1 pre-auth *disabled* on an account → request an AS-REP and crack it = **AS-REP roasting** (07.03).

**Find the DC and query LDAP:**

```bash
nslookup -type=SRV _ldap._tcp.dc._msdcs.corp.local
ldapsearch -x -H ldap://192.168.56.10 -b "dc=corp,dc=local" "(objectClass=user)" sAMAccountName
```

What to notice: AD attacks are mostly "ask the KDC for something it will happily give, then crack or reuse it offline." Clock skew > 5 min breaks Kerberos — sync time to the DC first.

## 5. Hands-on practice

Target: *your own AD lab (DC on `192.168.56.0/24`).*

1. Draw the five-step Kerberos flow from memory; label where each attack applies.
2. Find the DC by DNS SRV record.
3. Run an anonymous (or authenticated) `ldapsearch` and list a few usernames.
4. Validate a known credential with `nxc smb DC -u user -p pass`.
5. Define TGT, TGS, SPN, and krbtgt in your own words in `notes.md`.

## 6. Verification

- [ ] I can recite the Kerberos AS/TGS exchange.
- [ ] I located the DC via DNS.
- [ ] I queried LDAP for user objects.
- [ ] I can say which hash encrypts the TGT vs a TGS.

## 7. Check yourself

1. What is the difference between a TGT and a TGS?
2. Which account's hash encrypts the TGT, and why does that matter?
3. What is an SPN and which attack targets it?
4. Why does Kerberos care about the clock?

(Answers at the bottom.)

## 8. Ethics and safety note

Even enumeration touches a live directory. Only against your own lab DC or an authorized domain. Building the lab is covered in the Week 5 plan; keep it isolated. See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Save your Kerberos diagram, DC discovery, and LDAP output to `12-labs/<ad-lab>/`. Commit:

```bash
git add -A && git commit -m "redteam: add ad 07.01 (fundamentals)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `ldapsearch` anon denied | Anon binds disabled | Use credentials (`-D`/`-w`) |
| Can't find DC by DNS | Wrong resolver | Point DNS at the DC; use the domain FQDN |
| Kerberos `KRB_AP_ERR_SKEW` | Clock skew | `sudo ntpdate DC` / sync time to the DC |
| `nxc` fails | Wrong domain/format | Use `-d corp.local`; try `user@domain` |

## Further reading

- "Kerberos: The Definitive Guide" (concept); HackTricks AD methodology; TheHacker Recipes (AD).

## Answers

1. The TGT proves you authenticated (used to request service tickets); a TGS grants access to one specific service.
2. The `krbtgt` account's hash; stealing it lets an attacker forge arbitrary TGTs (Golden Ticket), owning the domain.
3. A Service Principal Name maps a service to an account; Kerberoasting requests that service's TGS to crack its account password.
4. Kerberos tickets are timestamped to prevent replay; clients and the KDC must agree on time within ~5 minutes.
