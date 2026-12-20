---
title: Hash Cracking with hashcat and John
status: draft
level: intermediate
time: 90 min
created: 2026-12-20
prerequisites: [04-password-attacks/01-wordlists-and-rules]
tools: [hashcat, john, hashid, hash-identifier]
lab-safe: yes
---

# Lesson 04.02 — Hash Cracking with hashcat and John

> After this lesson you can identify a hash type, choose the right mode, and crack lab hashes (MD5, bcrypt, NTLM, Kerberoast, /etc/shadow) with hashcat or John.

## 1. Concept

A **hash** is a one-way fingerprint of a password. You can't reverse it, so cracking = hash your guesses the same way and compare. The two tools: **hashcat** (GPU-fast, mode numbers) and **John the Jumbo** (flexible, great `*2john` helpers).

Analogy: you can't un-bake a cake, but if you bake cakes from every recipe until one matches, you've found the recipe.

New terms (→ `GLOSSARY.md`): **hash mode**, **salt**, **NTLM**, **Kerberoast (TGS) hash**, **unshadow**.

## 2. Why it matters

- **Defender's view:** shows why slow, salted hashes (bcrypt/argon2) and long passwords matter — fast unsalted MD5/NTLM fall in seconds.
- **Attacker's view:** a cracked hash from SQLi, `/etc/shadow`, or Kerberoasting (Lesson 07.03) becomes reusable credentials across the network.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `hashid '<hash>'` / `hash-identifier` | Guess the hash type |
| `hashcat -m 0 hash.txt rockyou.txt` | Crack raw MD5 (mode 0) |
| `hashcat -m 1000 ntlm.txt rockyou.txt` | Crack NTLM |
| `hashcat -m 1800 shadow.txt rockyou.txt` | Crack sha512crypt (`$6$`) |
| `hashcat -m 13100 tgs.txt rockyou.txt` | Crack Kerberoast TGS |
| `hashcat ... -r rules/best64.rule` | Add rule mangling |
| `hashcat ... -a 3 '?u?l?l?l?d?d?d?d'` | Mask (brute) attack |
| `hashcat --show hash.txt` | Show already-cracked results |
| `unshadow passwd shadow > u.txt; john u.txt` | John: crack Linux login hashes |
| `zip2john f.zip > z.txt; john z.txt` | John: crack a zip password |

**Common hashcat modes:** 0=MD5, 100=SHA1, 1000=NTLM, 1800=sha512crypt (`$6$`), 3200=bcrypt (`$2b$`), 13100=Kerberoast, 18200=AS-REP, 5600=NetNTLMv2.

## 4. Demonstration

**Identify, then crack an MD5** (e.g. from the SQLi dump in Lesson 02.03):

```bash
echo -n '5f4dcc3b5aa765d61d8327deb882cf99' > h.txt
hashid '5f4dcc3b5aa765d61d8327deb882cf99'   # → MD5
hashcat -m 0 h.txt /usr/share/wordlists/rockyou.txt
hashcat -m 0 h.txt /usr/share/wordlists/rockyou.txt --show
```

```text
5f4dcc3b5aa765d61d8327deb882cf99:password
```

**Crack Linux login hashes** with John (needs both files):

```bash
unshadow /tmp/passwd /tmp/shadow > unshadowed.txt
john --wordlist=/usr/share/wordlists/rockyou.txt unshadowed.txt
john --show unshadowed.txt
```

What to notice: match the **mode** to the hash format (`$6$`=1800, `$2b$`=3200). Wrong mode = "no hashes loaded" or garbage. Salted/slow hashes (bcrypt) are far slower — lean on a good wordlist + rules, not raw brute force.

## 5. Hands-on practice

Target: *lab hashes only (from your own DVWA/box dumps).*

1. Take the `admin` hash from your Lesson 02.03 dump; identify it with `hashid`.
2. Crack it with the correct `-m` mode + rockyou.
3. Grab `/etc/passwd` + `/etc/shadow` from a lab box (you've rooted); `unshadow` and crack with John.
4. Create a sample NTLM hash and crack it (`-m 1000`).
5. Add `-r best64.rule` to one run and note what else cracks.

## 6. Verification

- [ ] I identified a hash type before choosing a mode.
- [ ] I cracked at least two different hash formats.
- [ ] I used `--show`/`john --show` to retrieve results.
- [ ] I can name the mode numbers for MD5, NTLM, sha512crypt, bcrypt.

## 7. Check yourself

1. Why can't you "decrypt" a hash — what are you actually doing?
2. What does a salt change about cracking?
3. You have a hash starting `$6$`. What tool/mode, and why?
4. Why are bcrypt hashes so much slower to crack than NTLM?

(Answers at the bottom.)

## 8. Ethics and safety note

Only crack hashes you obtained legally in the lab or own. Cracked passwords are real secrets — store them in your box notes, never commit real credentials to a public repo (use `REDACTED` in writeups). See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Save the hash, mode, wordlist, and (redacted) result to `12-labs/<box>/`. Commit:

```bash
git add -A && git commit -m "redteam: add password 04.02 (hash cracking)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `No hashes loaded` | Wrong mode/format | Re-identify; strip usernames; check `--username` |
| Cracks nothing | Password not in list | Add rules, try a bigger/targeted list, mask attack |
| hashcat: no device | No GPU / driver | `--force` (CPU), or run John instead |
| John loads but idles | Format mismatch | `john --list=formats`; set `--format=...` |

## Further reading

- hashcat example-hashes page (mode reference); John the Ripper Jumbo docs; `*2john` helper list.

## Answers

1. Hashing is one-way; you hash guesses and compare, so you're searching for an input that produces the same hash.
2. A salt makes identical passwords hash differently, defeating precomputed (rainbow) tables and forcing per-hash work.
3. hashcat `-m 1800` (sha512crypt) or John; `$6$` is the sha512crypt prefix used in `/etc/shadow`.
4. bcrypt is deliberately slow and work-factored; NTLM is a single fast unsalted MD4, so billions/sec vs thousands/sec.
