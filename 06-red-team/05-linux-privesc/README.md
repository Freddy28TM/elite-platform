# 06-red-team/05-linux-privesc — Linux privilege escalation

You landed as `www-data` or a low-priv user; now you need root. This track is the
methodical Linux privesc workflow the OSCP expects: enumerate first, then abuse
the one misconfiguration that gets you to root.

| Lesson | Topic |
|--------|-------|
| 01 | Methodology and automated enumeration (linpeas) |
| 02 | SUID, SGID, and capabilities |
| 03 | Cron jobs, PATH, and wildcards |
| 04 | sudo misconfig and kernel exploits |

Only escalate on lab boxes you own or are authorized to test. See
[../../01-docs/ETHICS-AND-LEGAL.md](../../01-docs/ETHICS-AND-LEGAL.md).
