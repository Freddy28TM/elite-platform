# 07-blue-team/rules — Detection rules

Detection content for the blue-team track, grouped by engine. These are lab
rules: review and tune them before using anything resembling them in production.

| Path | Engine | Install |
|------|--------|---------|
| `lab-audit.rules` | Linux auditd | copy to `/etc/audit/rules.d/`, then `augenrules --load` |
| `sigma/*.yml` | Sigma (generic) | convert with `sigma` / `sigmac` to your SIEM's query language |
| `suricata/lab.rules` | Suricata IDS | include from `suricata.yaml`; local SIDs use `1000000-1999999` |
| `suricata/web-attacks.rules` | Suricata IDS | web-attack detections paired with `04-bug-bounty` / `06-red-team 02` |

### Sigma rule library

| File | Detects | ATT&CK | Pairs with |
|------|---------|--------|-----------|
| `linux-new-sudoers-file.yml` | sudoers change | T1548.003 | 06-red-team 05.04 |
| `linux-new-local-account.yml` | new/modified local account | T1136.001 | 06-red-team 06.04 |
| `linux-new-systemd-service.yml` | systemd unit added | T1543.002 | persistence |
| `linux-new-cron-job.yml` | cron job added | T1053.003 | 06-red-team 05.03 |
| `linux-sshd-config-change.yml` | sshd_config weakened | T1098.004 | persistence |
| `windows-kerberoasting-4769.yml` | RC4 TGS request | T1558.003 | 06-red-team 07.03 |
| `windows-certutil-download.yml` | certutil LOLBin download | T1105/T1218 | 06-red-team 09.02 |
| `windows-suspicious-potato-child.yml` | SeImpersonate/Potato to SYSTEM | T1134.001 | 06-red-team 06.02 |

The Linux rules depend on the audit keys in `lab-audit.rules` (`identity`,
`privilege`, `schedule`, `service`, `sshconfig`) — **deploy the rule and its log
source together.** The Windows rules assume Security 4769 and Sysmon
process-creation (Event ID 1) are being collected.

Each rule should have a matching note in `../templates/detection.md` describing
what it detects and its expected false positives. See the full offense↔defense
cross-reference in [`../ATTACK-DETECTION-MAP.md`](../ATTACK-DETECTION-MAP.md).
