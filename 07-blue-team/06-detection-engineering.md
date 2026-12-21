---
title: Detection Engineering with Sigma and ATT&CK
status: draft
level: intermediate
time: 90 min
created: 2026-12-19
prerequisites: [07-blue-team/02-network-detection, 07-blue-team/03-host-monitoring]
tools: [sigma-cli, ausearch]
lab-safe: yes
---

# Detection Engineering with Sigma and ATT&CK

> After this lesson you can turn a worry into a tested, documented detection.

## 1. Concept

**Detection engineering** treats alerts like software: design, test, review, improve. **Sigma** is a common language for log rules, converted to the query language of your platform, like sheet music that any instrument can play. **MITRE ATT&CK** is a catalogue of behaviours used to name what you cover.

Detect **behaviour** where you can. A file hash changes in seconds; the need to change a sudo rule does not.

## 2. Why it matters

- **Defender's view:** a few tested rules are worth more than hundreds nobody checks.
- **Attacker's view:** gaps between what is logged and what is alerted on are where they go unseen.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `pipx install sigma-cli` | Install the tool |
| `sigma check FILE` | Check a rule |
| `sigma list targets` | Supported platforms |
| `sigma plugin install NAME` | Add a platform |
| `sigma convert -t TARGET --without-pipeline FILE` | Convert a rule |

| Sigma field | Purpose |
|-------------|---------|
| `logsource` | Which logs it needs |
| `detection` | What to match, and the condition |
| `falsepositives` | Harmless causes |
| `level` | How urgent |

## 4. Demonstration

See `rules/sigma/linux-new-sudoers-file.yml`. It relies on the `privilege` audit key from lesson 03, so **the rule and its log source must be deployed together**.

1. **Question:** would we notice a changed sudo rule?
2. **Data:** the audit rules record it.
3. **Positive test** on the VM:

```bash
echo '# detection test' | sudo tee /etc/sudoers.d/zz-test
sudo ausearch -k privilege -i | tail
sudo rm /etc/sudoers.d/zz-test
```

4. **Negative test:** `sudo cat /etc/sudoers` must not match, because it only reads.
5. **Document** with `templates/detection.md`.
6. **Review** after a week: how many alerts, and how many were useful?

### A coverage table

| Behaviour | ATT&CK | Data | Rule | Tested |
|-----------|--------|------|------|--------|
| Sudo rule changed | T1548.003 | auditd `privilege` | `sigma/linux-new-sudoers-file.yml` | |
| Local account created | T1136.001 | auditd `identity` | `sigma/linux-new-local-account.yml` | |
| Systemd service added | T1543.002 | auditd `service` | `sigma/linux-new-systemd-service.yml` | |
| Cron job added | T1053.003 | auditd `schedule` | `sigma/linux-new-cron-job.yml` | |
| sshd_config weakened | T1098.004 | auditd `sshconfig` | `sigma/linux-sshd-config-change.yml` | |

The rows above now ship as rule files in `rules/sigma/`; your job in the practice
section is to give each a positive and a negative test and record the dates. The
`rules/` library also includes Windows detections (Kerberoasting, certutil
download, Potato abuse) that pair with the `06-red-team` attacks — see
[`ATTACK-DETECTION-MAP.md`](ATTACK-DETECTION-MAP.md).

## 5. Hands-on practice

1. Check the sample rule and convert it for one platform.
2. Write rules for the three "To do" rows.
3. Give each a positive and a negative test on your VM.
4. Fill in a `detection.md` for one of them.

## 6. Verification

- [ ] `sigma check` passes on every rule.
- [ ] Each rule has both tests, with dates.

## 7. Check yourself

1. Why is a perfect rule useless without its log source?
2. What makes an alert actionable?
3. Does covering a technique once mean it is fully covered?

## 8. Ethics and safety note

Test with harmless actions on your own systems. Do not name real organisations or people in rules.

## 9. Documentation

Commit with `blueteam: complete lesson 06 (detection engineering)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Converted rule finds nothing | Field names differ | Use the platform's pipeline to map them |
| Too many alerts | Normal administration | Exclude the specific known cause, and record why |

## Further reading

- sigmahq.io, attack.mitre.org

## Answers

1. The events it looks for never arrive.
2. The receiver knows what happened, why it matters, and what to do next.
3. No. A technique can be carried out in many ways.
