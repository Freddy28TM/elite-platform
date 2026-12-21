# 07: Blue Team

Track F of `01-docs/CURRICULUM.md`: notice, investigate, and recover.

**Before you start:** RHCSA modules 01 to 05, 13, and 18, and networking lessons 01 to 05.

| # | Lesson | Status |
|---|--------|--------|
| 01 | [Logging fundamentals](01-logging-fundamentals.md) | draft |
| 02 | [Network detection: Suricata and Zeek](02-network-detection.md) | draft |
| 03 | [Host monitoring: auditd and Wazuh](03-host-monitoring.md) | draft |
| 04 | [Incident response](04-incident-response.md) | draft |
| 05 | [Digital forensics](05-digital-forensics.md) | draft |
| 06 | [Detection engineering: Sigma and ATT&CK](06-detection-engineering.md) | draft |

| Folder / file | Contents |
|--------|----------|
| [`ATTACK-DETECTION-MAP.md`](ATTACK-DETECTION-MAP.md) | Every offensive technique (Tracks C–E) paired with its detection here |
| `rules/` | Lab rules: auditd, Suricata (incl. web attacks), and a Sigma library (Linux persistence + Windows/AD attacks) |
| `templates/` | Incident report and detection record |

**Offense pairs with defense.** Each core attack in `06-red-team` and
`04-bug-bounty` has a detection in the map above and, where practical, a ready
Sigma/Suricata rule in `rules/`. Learn the attack, then build or test its
detection — that loop is the point of this track.

Real logs, captures, and evidence never go in git.
