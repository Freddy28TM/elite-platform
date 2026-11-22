# Lesson 5 — Common Services and What They Mean

## Why This Lesson Matters

When you scan a target, you'll see a list of open ports. Each port usually has a **service** running behind it. Knowing what each service does — and how it's attacked — turns a scan into an attack plan.

This lesson is a **reference**. Come back to it every time you scan.

---

## The Big Services You'll See on OSCP-Style Boxes

### Port 21 — FTP (File Transfer Protocol)

**What it does:** Transfers files between client and server.

**Common weaknesses:**
- **Anonymous login** — some servers allow login with username `anonymous` and any password
- **Weak credentials** — `admin:admin`, `ftp:ftp`
- **Old versions** — vsftpd 2.3.4 has a famous backdoor (CVE-2011-2523)
- **Writable directories** — sometimes you can upload files (e.g., webshells)

**How to enumerate:**

ftp <target>            # try anonymous
nmap --script ftp-anon <target>

Port 22 — SSH (Secure Shell)

What it does: Encrypted remote login to Linux/Unix systems.

Common weaknesses:

    Weak credentials — try common usernames/passwords from password lists

    Old versions — may have CVEs (rare, but check)

    Reused keys — if you find an SSH private key elsewhere on the box, try it

How to enumerate:

ssh user@<target>       # try to connect
nmap -sV -p22 <target>  # get version

Red team note: SSH itself is usually secure. You attack it with credentials, not exploits.
Port 23 — Telnet

What it does: Old, unencrypted remote login (predecessor to SSH).

Common weaknesses:

    Plaintext credentials — everything is sent unencrypted (sniffable)

    Default credentials — very common on embedded devices and old systems

    Old versions

Red team note: If Telnet is open, try default creds. If it works, you're in.
Port 25 — SMTP (Simple Mail Transfer Protocol)

What it does: Sends email.

Common weaknesses:

    User enumeration — VRFY or EXPN commands can reveal valid users

    Open relay — server forwards mail for anyone (spam relay)

    Default credentials

How to enumerate:

nc <target> 25          # connect and try VRFY root
nmap --script smtp-enum-users <target>

Port 53 — DNS (Domain Name System)

What it does: Resolves domain names to IPs.

Common weaknesses:

    Zone transfer — if misconfigured, lets you dump the entire DNS zone (all hostnames/IPs)

    DNS cache poisoning

How to enumerate:

dig axfr @<target> example.com
nmap --script dns-zone-transfer <target>

Port 80 / 443 — HTTP / HTTPS (Web)

What it does: Serves web content.

Common weaknesses (this is where most bugs live):

    SQL injection — inject SQL into web app inputs

    Command injection — inject OS commands

    File inclusion (LFI/RFI) — read or include files

    Directory traversal — access files outside web root

    File upload — upload a webshell

    Default creds on admin panels

    Outdated CMS (WordPress, Joomla, Drupal) with known CVEs

How to enumerate:

whatweb http://<target>                    # identify tech
gobuster dir -u http://<target> -w <wordlist>  # find directories
nikto -h http://<target>                   # scan for issues
curl -I http://<target>                    # check headers

Red team note: Web is huge. Most OSCP boxes have a web vector.
Port 139 / 445 — SMB / NetBIOS (Windows File Sharing)

What it does: Shares files and printers on Windows networks.

Common weaknesses:

    Null sessions — connect with no credentials

    Anonymous shares — accessible without auth

    Weak credentials

    EternalBlue (MS17-010) — famous RCE on unpatched Windows

    Writeable shares — drop a payload

How to enumerate:

smbclient -L //<target>/ -N           # list shares anonymously
enum4linux -a <target>                 # full SMB enumeration
smbmap -H <target>                     # list shares with permissions
nmap --script smb-enum-shares,smb-enum-users <target>

Red team note: SMB is huge for Windows/AD attacks.
Port 3306 — MySQL

What it does: Database server.

Common weaknesses:

    No password on root

    Weak credentials

    Version CVEs

    Misconfigured permissions

How to enumerate:

mysql -h <target> -u root -p          # try no password
nmap --script mysql-info,mysql-enum <target>

Port 3389 — RDP (Remote Desktop Protocol)

What it does: Graphical remote login to Windows.

Common weaknesses:

    BlueKeep (CVE-2019-0708) — RCE on old Windows

    Weak credentials — try password sprays

    NLA bypass — sometimes possible

How to enumerate:

nmap --script rdp-enum-encryption <target>
xfreerdp /v:<target> /u:user        # connect

The Attack Strategy

For every open port, ask:

    What service is running?

    What version?

    Is there a known CVE for that version? → searchsploit

    Does it allow anonymous / default credentials?

    Can I read, write, or execute something?

If yes to any → that's your way in.
The Order of Enumeration (Practical)

When you land on a box, check services in this order:

    HTTP/HTTPS (80, 443, 8080) — web apps are where most bugs are

    SMB (139, 445) — Windows shares, often leaks info

    FTP (21) — check anonymous

    SSH (22) — try default/leaked credentials

    Databases (3306, 5432) — check for no-auth

    Everything else — research per service

Summary

    Every open port = a potential attack surface

    Know what each service does and its common weaknesses

    Enumerate first, exploit second

    Look for: default creds, anonymous access, known CVEs, misconfigs

    Web and SMB are the biggest targets on OSCP-style boxes

Key Terms
Term	Meaning
Anonymous login	Access without credentials
Null session	SMB connection with no auth
Zone transfer	DNS dump of all records
CVE	Publicly disclosed vulnerability ID
CMS	Content Management System (WordPress, Joomla)
Enumeration	Gathering info about a service before attacking
Check Your Understanding

Answer in your own words (short, plain — no copying):

   1.What is anonymous FTP, and why is it a red team concern?

   2.Why is SMB (port 445) a big target on Windows networks?

   3. What is a DNS zone transfer, and what does it give you?

   4.Name two common web application weaknesses.

   5. When you see a port open, what's the first question you should ask

## Model Answers (My Own Understanding)

### Q1. What is anonymous FTP, and why is it a red team concern?

Anonymous FTP is a server configuration that allows anyone to log in without real credentials — usually with the username `anonymous` and any password. It's a red team concern because an attacker can access files without authentication and sometimes upload to writable directories.

### Q2. Why is SMB (port 445) a big target on Windows networks?

SMB shares files and printers on Windows networks. It's a big target because it commonly allows:
- Null sessions (connection with no credentials)
- Anonymous access to shares
- Weak credentials
- Easy payload drops on writable shares

It's also the protocol exploited by famous bugs like EternalBlue (MS17-010).

### Q3. What is a DNS zone transfer, and what does it give you?

A DNS zone transfer is a mechanism for copying the entire DNS database (all records) from one server to another. If a DNS server is misconfigured to allow transfers from anyone, an attacker can dump every hostname and IP in that zone — giving a full map of the internal network.

(Note: plain "DNS" resolves names to IPs; a "zone transfer" is a specific, dumpable operation.)

### Q4. Name two common web application weaknesses.

- SQL injection (SQLi)
- Command injection (CMDi)
- File inclusion (LFI / RFI)
- Directory traversal
- File upload vulnerabilities
- Cross-site scripting (XSS)

### Q5. When you see a port open, what's the first question you should ask?

First: "What service is running, and what version?"

Then: "Can I read, write, or execute something on it?"
