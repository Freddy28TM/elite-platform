---
title: How AV/EDR Detect, and Evasion Concepts
status: draft
level: advanced
time: 75 min
created: 2026-12-20
prerequisites: [10-payloads/02-msfvenom]
tools: [defender, amsi, sysmon]
lab-safe: yes
---

# Lesson 09.01 — How AV/EDR Detect, and Evasion Concepts

> After this lesson you can explain the main detection mechanisms (signatures, heuristics, AMSI, behavioural/EDR telemetry) and the categories of evasion, so bypasses make sense instead of being magic incantations.

## 1. Concept

Defenses detect in layers:

- **Signature:** matches known-bad bytes/hashes (classic AV). Beaten by changing the bytes.
- **Heuristic/static:** flags suspicious structure (packed, known API patterns) without running it.
- **AMSI** (Windows Antimalware Scan Interface): lets AV inspect scripts/commands *at runtime* (PowerShell, VBScript, .NET) even if obfuscated on disk.
- **Behavioural / EDR:** watches what a process *does* — injecting into lsass, spawning cmd from Word, odd network beacons — via telemetry (ETW, Sysmon, kernel callbacks).

Analogy: signatures are a wanted-poster photo; heuristics are "looks shifty"; AMSI is a guard reading your note out loud as you unfold it; EDR is cameras watching your behaviour all night.

New terms (→ `GLOSSARY.md`): **signature**, **heuristic**, **AMSI**, **EDR**, **ETW**, **IOC**, **behavioural detection**.

## 2. Why it matters

- **Defender's view:** this *is* the blue-team syllabus — knowing evasion categories tells you where to place detections (disk vs memory vs behaviour) and why layered defense works.
- **Attacker's view:** OSCP rarely requires heavy EDR bypass, but you must handle basic Defender/AMSI. CRTO goes deeper. Understanding the layer that caught you tells you what to change.

## 3. The evasion categories

| Category | Defeats which layer | Example idea |
|---------|--------------|--------------|
| **Obfuscation / re-encoding** | Static signatures | Rename vars, encode strings, recompile (09.02) |
| **Packing / crypting** | Static/heuristic | Encrypt payload, decrypt in memory |
| **AMSI bypass** | AMSI runtime scan | Patch/avoid the AMSI function (lab only) |
| **In-memory execution** | On-disk AV | Never write the payload to disk |
| **Living off the land** | "unknown binary" flags | Use trusted built-in tools (09.02) |
| **Behavioural blending** | EDR behaviour | Avoid classic injection/parent-child patterns |

## 4. Demonstration

**See detection happen (your lab Windows VM with Defender on):**

```powershell
# a raw msfvenom exe is usually caught on write:
#   "Operation did not complete successfully because the file contains a virus"
# a plain AMSI-triggering string is blocked in-memory:
'AmsiScanBuffer'   # typing known-flagged content into PowerShell is scanned by AMSI
```

Check what's watching:

```powershell
Get-MpComputerStatus | select RealTimeProtectionEnabled, AMSIEnabled
Get-MpThreatDetection                        # what Defender flagged
```

On the blue-team side, the same actions light up Sysmon:

```text
Sysmon EventID 1 (Process Create): powershell.exe with encoded command
Sysmon EventID 7 (Image Load): unusual .NET assembly load
```

What to notice: *where* you got caught dictates the fix. Caught on disk write → it's static (obfuscate / go in-memory). Caught when a script runs → it's AMSI (runtime). Caught after it runs and beacons → it's behavioural/EDR (change behaviour, not bytes). This diagnostic loop is the whole skill. For hands-on bypass mechanics, use maintained tooling (e.g. the standard AMSI-bypass one-liners, ScareCrow, Nim/Go loaders) in your lab — this lesson gives the *why*, not a copy-paste weaponized dropper.

## 5. Hands-on practice

Target: *your own Windows lab VM (you may toggle Defender since you own it).*

1. Drop a stock msfvenom exe; observe the on-write detection and the Defender log.
2. Enable Sysmon; run a benign encoded PowerShell command; find the Event ID 1 entry.
3. Identify, for one blocked payload, *which layer* caught it (disk/AMSI/behaviour).
4. Write the matching evasion category next to each.
5. Cross-reference with `07-blue-team/06-detection-engineering.md` — write one detection you'd build.

## 6. Verification

- [ ] I can name four detection mechanisms.
- [ ] I observed a detection and identified its layer.
- [ ] I mapped each evasion category to the layer it defeats.
- [ ] I wrote one detection idea from the defender's side.

## 7. Check yourself

1. What does AMSI add over on-disk signature scanning?
2. If a payload is caught only when it executes (not on disk), which layer is it?
3. Why does recompiling/obfuscating not help against behavioural EDR?
4. How does understanding the detection layer guide your next move?

(Answers at the bottom.)

## 8. Ethics and safety note

Evasion knowledge is dual-use. Only test on systems you own or are authorized to test, and only disable AV on your *own* lab machines. Never deploy evasive malware against anyone — that's a crime regardless of intent. The defender's use (building detections) is the primary value here. See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Save which layer caught each payload and your detection ideas to `12-labs/<box>/`. Commit:

```bash
git add -A && git commit -m "redteam: add evasion 09.01 (av/edr concepts)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Nothing gets flagged | Defender off | Enable real-time protection to study detection |
| Can't tell which layer | No telemetry | Install Sysmon; read Defender + Sysmon logs together |
| AMSI not triggering | Disabled/old build | Confirm `AMSIEnabled`; use a current Windows build |

## Further reading

- MITRE ATT&CK "Defense Evasion" (TA0005); Microsoft AMSI docs; `07-blue-team/06-detection-engineering.md`.

## Answers

1. Runtime inspection of scripts/commands/.NET in memory, so it can catch malicious content even when it was obfuscated or generated at runtime.
2. The runtime/AMSI layer (or behavioural), since the on-disk bytes passed but execution was inspected.
3. EDR flags actions (injection, suspicious parent-child, beaconing), which stay the same no matter how the bytes are rearranged.
4. It tells you what to change — bytes (static), runtime script content (AMSI), or behaviour (EDR) — instead of guessing.
