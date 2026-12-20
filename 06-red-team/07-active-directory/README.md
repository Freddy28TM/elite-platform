# 06-red-team/07-active-directory — Active Directory attacks

Active Directory is the heart of most enterprise networks and the centerpiece of
the modern OSCP exam. This track builds from "what is a domain" to a full
compromise chain: enumerate → harvest credentials → move laterally → dominate
the domain.

| Lesson | Topic |
|--------|-------|
| 01 | AD fundamentals (domains, Kerberos, LDAP) |
| 02 | AD enumeration (BloodHound, PowerView) |
| 03 | Kerberoasting and AS-REP roasting |
| 04 | Credential access: Pass-the-Hash / Pass-the-Ticket |
| 05 | ACL abuse and delegation |
| 06 | DCSync, Golden Ticket, and domain dominance |

Build your own AD lab (one DC + members) on the isolated subnet. Never run any
of this against a domain you do not own or are not authorized to test. See
[../../01-docs/ETHICS-AND-LEGAL.md](../../01-docs/ETHICS-AND-LEGAL.md).
