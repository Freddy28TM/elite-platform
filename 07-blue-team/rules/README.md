# 07-blue-team/rules — Detection rules

Detection content for the blue-team track, grouped by engine. These are lab
rules: review and tune them before using anything resembling them in production.

| Path | Engine | Install |
|------|--------|---------|
| `lab-audit.rules` | Linux auditd | copy to `/etc/audit/rules.d/`, then `augenrules --load` |
| `sigma/*.yml` | Sigma (generic) | convert with `sigma` / `sigmac` to your SIEM's query language |
| `suricata/lab.rules` | Suricata IDS | include from `suricata.yaml`; local SIDs use `1000000-1999999` |

Each rule should have a matching note in `../templates/detection.md` describing
what it detects and its expected false positives.
