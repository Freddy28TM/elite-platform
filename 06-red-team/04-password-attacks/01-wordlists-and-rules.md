---
title: Wordlists and Rules
status: draft
level: beginner
time: 45 min
created: 2026-12-20
prerequisites: [01-recon/07-enumeration-methodology]
tools: [cewl, crunch, hashcat, john, wordlists]
lab-safe: yes
---

# Lesson 04.01 — Wordlists and Rules

> After this lesson you can pick the right wordlist for a target, build a custom one from a site, and apply rules to multiply a list without storing a giant file.

## 1. Concept

A **wordlist** is a file of candidate passwords (or usernames, or paths). Cracking and brute-forcing are only as good as the list. **Rules** are transformations (append a year, capitalize, swap `a→@`) applied on the fly so a small list covers many realistic variants.

Analogy: a wordlist is a key ring; rules are a machine that files new keys from each one so you don't have to carry millions.

New terms (→ `GLOSSARY.md`): **wordlist**, **mangling rule**, **mask**, **targeted wordlist**.

## 2. Why it matters

- **Defender's view:** understanding how predictable passwords get cracked (Season+Year, Company123!) justifies length/complexity policy and MFA.
- **Attacker's view:** `rockyou.txt` cracks weak hashes instantly; a *targeted* list built from the company's own words cracks the ones that matter.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `ls /usr/share/wordlists/` | See installed lists (rockyou, SecLists) |
| `gzip -d /usr/share/wordlists/rockyou.txt.gz` | Unpack rockyou (first time) |
| `cewl -d 2 -m 5 -w site.txt http://target` | Scrape a site into a wordlist |
| `crunch 8 8 -t Pass%%%% -o out.txt` | Generate by pattern/length |
| `hashcat --stdout list.txt -r rules/best64.rule` | Preview rule-mangled words |
| `john --wordlist=list --rules --stdout` | John's rule engine preview |
| `awk 'length>=8' list > filtered` | Trim to policy length |

## 4. Demonstration

**Standard list:** `rockyou.txt` (~14M real leaked passwords) is the default first attempt.

**Targeted list from the target's own site:**

```bash
cewl -d 2 -m 5 -w corp-words.txt http://192.168.56.141
wc -l corp-words.txt
```

```text
312 corp-words.txt
```

**Multiply with rules** instead of storing variants:

```bash
hashcat --stdout corp-words.txt -r /usr/share/hashcat/rules/best64.rule | head
```

```text
Summer
Summer1
Summer!
Summ3r
summer2024
...
```

What to notice: 312 base words × a rule file becomes hundreds of thousands of candidates with no extra disk use. For cracking you pass the rule to hashcat directly (`-r best64.rule`), not via stdout.

**Masks** for structured guesses (e.g. 4 digits after a word): `?u?l?l?l?l?d?d?d?d` describes "Upper+4 lower+4 digits" — covered in Lesson 04.02.

## 5. Hands-on practice

Target: *a lab web app and lab hashes only.*

1. Unpack `rockyou.txt`; count its lines.
2. Run `cewl` against your lab web app; inspect the output.
3. Preview `best64.rule` applied to your cewl list with `--stdout`.
4. Build a small `crunch` list for a known pattern (e.g. `Lab####`).
5. Filter a list to ≥8 chars with `awk` and note the size change.

## 6. Verification

- [ ] I can locate rockyou and SecLists on disk.
- [ ] I generated a targeted list from a site with cewl.
- [ ] I previewed rule-mangled candidates.
- [ ] I can explain when to use a mask vs a wordlist.

## 7. Check yourself

1. Why is a targeted (cewl) list often better than rockyou for a specific org?
2. What problem do rules solve that storing variants does not?
3. When is a mask attack more appropriate than a wordlist?
4. Where does `rockyou.txt` live and why is it the common first choice?

(Answers at the bottom.)

## 8. Ethics and safety note

Wordlists contain real leaked passwords — handle as sensitive. Only build site-scraped lists from targets you're authorized to test (cewl crawls the site). See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Save custom lists and the commands that built them to `12-labs/<box>/` or `13-tools/`. Commit:

```bash
git add -A && git commit -m "redteam: add password 04.01 (wordlists and rules)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| No rockyou | Not unpacked | `gzip -d /usr/share/wordlists/rockyou.txt.gz` |
| cewl returns little | Small/JS-heavy site | Lower `-m`, raise `-d`; add `--with-numbers` |
| crunch file huge | Keyspace too big | Use a tighter `-t` pattern or a mask instead |
| Rules do nothing | Wrong path | Rules live under `/usr/share/hashcat/rules/` |

## Further reading

- SecLists; hashcat rule-based attack docs; the `best64`/`rockyou-30000` rule sets.

## Answers

1. People reuse company/product/local terms; a scraped list captures those, which generic leaks may miss.
2. Rules generate variants at runtime, covering huge keyspaces without storing enormous files.
3. When the password structure is known/constrained (fixed length, known charset pattern), a mask is far more efficient.
4. `/usr/share/wordlists/rockyou.txt(.gz)`; it's a large set of real leaked passwords, so it cracks weak ones fast.
