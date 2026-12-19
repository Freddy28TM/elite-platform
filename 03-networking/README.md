# 03-networking

Track B of `01-docs/CURRICULUM.md`. Everything in security rides on networks, so this track comes before web, exploitation, and detection.

## Lessons

| # | Lesson | You will be able to | Status |
|---|--------|--------------------|--------|
| 01 | `01-how-networks-work.md` | Explain layers and trace a packet end to end | draft |
| 02 | `02-addressing-and-subnetting.md` | Subnet IPv4 by hand and check it with a tool | draft |
| 03 | `03-dns.md` | Query DNS and explain each record type | draft |
| 04 | `04-http-and-tls.md` | Read an HTTP exchange and a TLS certificate | draft |
| 05 | `05-packet-analysis.md` | Capture and filter your own traffic | draft |
| 06 | Scanning with nmap: see the notes in `06-red-team/01-recon/` | Not yet a full lesson here | in progress |
| 07 | `07-firewalls-and-segmentation.md` | Design and test a segmented lab network | draft |

Related notes already in `06-red-team/01-recon/` (ports and protocols, packets and firewalls, nmap, common services) support lessons 05 to 07.

## How to work through a lesson

1. Read the **Concept** and **Why it matters** sections.
2. Type every command yourself in the **Demonstration**. Compare your output with the one shown. Outputs marked *illustrative* will differ on your machine, and that is expected.
3. Do the **Hands-on practice** on your own machine only.
4. Answer **Check yourself** before reading the answers.
5. Save your own output in `03-networking/labs/` and mark the lesson `complete` in its front matter only after you have run everything.

## Safety

All exercises use your own machine (`127.0.0.1`), your own lab network, or `example.com` (a domain reserved for documentation). Do not point scanning or capture tools at networks you do not own. See `01-docs/ETHICS-AND-LEGAL.md`.
