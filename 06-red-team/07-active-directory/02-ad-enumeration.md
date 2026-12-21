---
title: AD Enumeration (BloodHound, PowerView)
status: draft
level: intermediate
time: 90 min
created: 2026-12-20
prerequisites: [07-active-directory/01-ad-fundamentals]
tools: [bloodhound, netexec, powerview, ldapdomaindump]
lab-safe: yes
---

# Lesson 07.02 — AD Enumeration (BloodHound, PowerView)

> After this lesson you can map a domain's users, groups, sessions, and ACLs, collect it with BloodHound, and read the graph to find the shortest path to Domain Admin.

## 1. Concept

Once you have *any* domain credential (even a low-priv one), you enumerate the whole directory: users, groups, computers, who's logged in where, and which objects have rights over which. **BloodHound** ingests this and draws a graph; **PowerView**/`netexec` gather it. The goal is finding an *attack path*: a chain of memberships/rights from you to Domain Admin.

Analogy: BloodHound is a subway map of the domain. You're at one station; it shows every route to the station marked "Domain Admin."

New terms (→ `GLOSSARY.md`): **collector (SharpHound)**, **attack path**, **ACL/ACE**, **session**, **DACL**, **high-value target**.

## 2. Why it matters

- **Defender's view:** running BloodHound on your *own* domain reveals the same dangerous paths attackers find — unexpected admin rights, excessive ACLs, stale sessions. It's a top blue-team audit tool.
- **Attacker's view:** it converts a confusing directory into a clear "do these three steps to DA," saving hours of manual LDAP work.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `nxc smb DC -u u -p p --users` | Dump domain users |
| `nxc smb SUBNET -u u -p p` | Find hosts / check cred validity |
| `nxc ldap DC -u u -p p --bloodhound --collection All` | Collect BloodHound data |
| `bloodhound-python -d corp.local -u u -p p -c All -ns DC_IP` | Python collector (from Linux) |
| `ldapdomaindump -u 'corp\u' -p p DC` | HTML/JSON directory dump |
| PowerView `Get-NetUser`, `Get-NetGroup`, `Find-LocalAdminAccess` | On-host enumeration |
| PowerView `Get-ObjectAcl -ResolveGUIDs` | ACL/ACE enumeration |

## 4. Demonstration

**Collect from Linux with any valid creds:**

```bash
nxc ldap 192.168.56.10 -u jdoe -p 'Spring2026!' --bloodhound --collection All --dns-server 192.168.56.10
```

```text
LDAP  192.168.56.10  Resolved collection methods: group, acl, session, ...
LDAP  192.168.56.10  Done! Compressed into ./corp_bloodhound.zip
```

Import the zip into the BloodHound GUI, mark your user as **Owned**, and run the built-in query **"Shortest Paths to Domain Admins from Owned Principals."**

```text
jdoe ─MemberOf→ HelpDesk ─GenericAll→ svc_backup ─MemberOf→ Backup Operators ─→ DC
```

That graph tells you exactly what to do: abuse `GenericAll` on `svc_backup` (Lesson 07.05) → use Backup Operators rights on the DC.

**On-host with PowerView:**

```powershell
. .\PowerView.ps1
Get-NetUser | select samaccountname,description     # creds in descriptions!
Get-NetGroupMember "Domain Admins"
Find-LocalAdminAccess                                # where am I local admin?
Get-NetUser -SPN | select samaccountname,serviceprincipalname   # Kerberoast targets
```

What to notice: enumerate with the *lowest* creds you have; BloodHound's pre-built queries ("Kerberoastable users", "Shortest path to DA") do the thinking. Check user `description` fields — admins leave passwords there constantly.

## 5. Hands-on practice

Target: *your own AD lab.*

1. With a low-priv domain cred, collect data via `nxc ... --bloodhound` or `bloodhound-python`.
2. Import into BloodHound; mark your principal as Owned.
3. Run "Shortest Paths to Domain Admins from Owned Principals."
4. List the edges in the shortest path and map each to a later lesson.
5. Cross-check with PowerView: dump users, find SPNs, check local-admin access.

## 6. Verification

- [ ] I collected and imported BloodHound data.
- [ ] I found at least one path toward Domain Admin.
- [ ] I identified Kerberoastable/AS-REP-able users.
- [ ] I can explain each edge type on my path.

## 7. Check yourself

1. What is an "attack path" in BloodHound?
2. Why mark your user as "Owned"?
3. Name two things PowerView finds that are quick wins.
4. Why enumerate with the lowest-privilege credential available?

(Answers at the bottom.)

## 8. Ethics and safety note

Collection generates heavy LDAP/SMB traffic and is a known IOC. Lab/authorized domains only. The data (users, hashes-to-be) is sensitive — keep it in your lab folder, not a public repo. See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Save the collection zip, screenshots of the path, and PowerView output to `12-labs/<ad-lab>/`. Commit:

```bash
git add -A && git commit -m "redteam: add ad 07.02 (enumeration)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Collection empty | Wrong DNS / creds | Set `--dns-server DC`; verify creds with `nxc smb` |
| BloodHound won't import | Version mismatch | Match collector to BloodHound (CE vs legacy) |
| PowerView blocked | AMSI/Defender | `-ep bypass`, AMSI bypass (lab), or use `nxc`/python |
| No path to DA | Need more owned nodes | Collect sessions; crack a roastable user first (07.03) |

## Further reading

- BloodHound docs and built-in queries; PowerView cheat sheet; TheHacker Recipes AD enumeration.

## Answers

1. A chain of group memberships and object rights that leads from a principal you control to a high-value target like Domain Admin.
2. BloodHound then computes paths *from* your controlled node to targets, showing the exact steps you can take.
3. SPN accounts (Kerberoast targets), local-admin access, and credentials left in `description` fields — any two.
4. It reflects realistic access, avoids tipping your hand, and proves the path works from where you actually stand.
