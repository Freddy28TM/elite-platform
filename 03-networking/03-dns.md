---
title: DNS, the Internet's Phone Book
status: draft
level: beginner
time: 60 min
created: 2026-11-22
prerequisites: [03-networking/01-how-networks-work]
tools: [dig, host, resolvectl]
lab-safe: yes
---

# DNS, the Internet's Phone Book

> After this lesson you can query DNS, explain each common record type, and say why DNS matters to both attackers and defenders.

## 1. Concept

Computers connect by IP address, people remember names. **DNS** (Domain Name System) translates names such as `example.com` into addresses.

How a lookup works:

1. Your machine asks a **recursive resolver** (usually your router or your provider, or one you configured).
2. If it does not know, the resolver asks a **root server**, which points to the **TLD server** (for `.com`), which points to the domain's **authoritative server**.
3. The authoritative server gives the answer. The resolver caches it for the record's **TTL** (time to live, in seconds).

Common record types:

| Type | Meaning | Example answer |
|------|---------|----------------|
| A | Name to IPv4 address | `93.184.216.34` |
| AAAA | Name to IPv6 address | `2606:2800:...` |
| CNAME | Alias to another name | `www.example.com -> example.com` |
| MX | Mail servers for the domain | `10 mail.example.com` |
| NS | Authoritative name servers | `a.iana-servers.net` |
| TXT | Free text (SPF, verification tokens) | `"v=spf1 -all"` |
| PTR | Address back to name (reverse lookup) | `host.example.com` |

## 2. Why it matters

- **Defender's view:** DNS logs show which names a machine contacts. Odd or newly registered domains are a classic sign of malware calling home. Misconfigured records (dangling CNAMEs, open zone transfers) create risk.
- **Attacker's view:** DNS reveals the **attack surface**: subdomains, mail servers, third-party services. That is why enumeration begins here. Querying public DNS is passive reconnaissance; brute-forcing thousands of names against a target's own name servers is not passive, so check the program rules first.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `dig NAME` | Query the A record (and show the full response) |
| `dig +short NAME TYPE` | Just the answer, for any type |
| `dig @SERVER NAME` | Ask a specific resolver |
| `dig +trace NAME` | Follow the lookup from the root servers down |
| `dig -x ADDRESS` | Reverse lookup |
| `host NAME` | Short, friendly lookup |
| `resolvectl status` | Which resolvers this machine uses (systemd systems) |
| `cat /etc/resolv.conf` | The resolver configuration file |

## 4. Demonstration

Use `example.com`, a domain reserved for documentation. Output is *illustrative*; addresses and TTLs change.

```bash
dig +short example.com A
dig +short example.com MX
dig +short example.com NS
dig +short example.com TXT
```

```text
93.184.216.34          # A
0 .                    # MX ("null MX": this domain accepts no mail)
a.iana-servers.net.    # NS
b.iana-servers.net.
"v=spf1 -all"          # TXT: SPF says no server may send mail for this domain
```

Read the full response once:

```bash
dig example.com A
```

```text
;; ->>HEADER<<- opcode: QUERY, status: NOERROR
;; ANSWER SECTION:
example.com.   3600  IN  A  93.184.216.34
;; Query time: 22 msec
;; SERVER: 192.168.100.1#53(192.168.100.1)
```

Notice `status: NOERROR` (a successful answer), the **TTL** `3600` (it may be cached for an hour), and `SERVER`, which tells you which resolver answered.

Compare two resolvers and watch the lookup from the top:

```bash
dig @1.1.1.1 +short example.com
dig +trace example.com | head -20
```

## 5. Hands-on practice

Target: public DNS for `example.com` and for a domain **you own**, if any.

1. Run `cat /etc/resolv.conf` and `resolvectl status`. Write down which resolver you use.
2. Query A, AAAA, MX, NS, and TXT for `example.com`.
3. Run `dig +trace example.com` and mark the root, TLD, and authoritative steps in your notes.
4. Run `dig -x 1.1.1.1 +short`. What name comes back?
5. Query a name that does not exist (`dig does-not-exist.example.com`). Which `status:` do you see? (Expected: `NXDOMAIN`.)
6. Query the same name twice and compare the TTL. Did it drop?

## 6. Verification

- [ ] I can explain the path from my machine to the authoritative server.
- [ ] I can name five record types and what each is for.
- [ ] I know which resolver my machine uses.
- [ ] My notes are saved in `03-networking/labs/03-dns.md`.

## 7. Check yourself

1. What does a TTL control?
2. What is the difference between a recursive resolver and an authoritative server?
3. Which record type tells you where a domain's email goes?
4. What does `NXDOMAIN` mean?
5. Why is DNS useful to a defender watching for malware?

## 8. Ethics and safety note

Looking up public records for a domain is normal. Before you run bulk subdomain brute forcing or zone-transfer attempts against a real organization, read its policy: many programs allow passive DNS but limit active enumeration. Never attempt a zone transfer (`dig AXFR`) against servers you have not been authorized to test.

## 9. Documentation

```bash
nano 03-networking/labs/03-dns.md
git add -A && git commit -m "networking: complete lesson 03 dns"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `dig: command not found` | Package missing | `sudo apt-get install -y dnsutils` |
| `connection timed out; no servers could be reached` | No network or resolver down | Try `dig @1.1.1.1 ...`; check lesson 01 |
| Different answers from two resolvers | Caching or geo-based answers | Normal for large sites; compare TTLs |

## Further reading

- `man dig`
- RFC 1034 and RFC 1035 (DNS concepts and implementation)

## Answers

1. How long a resolver may cache the answer before asking again.
2. A recursive resolver does the searching on your behalf and caches; an authoritative server holds the real records for a domain and gives the final answer.
3. **MX.**
4. The name does not exist.
5. DNS logs reveal every name a machine looks up, so unusual or newly registered domains stand out and can be blocked or investigated.
