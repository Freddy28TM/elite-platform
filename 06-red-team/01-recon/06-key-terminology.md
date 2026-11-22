# Key Terminology — Red Team

## Scan vs Search vs Enumerate vs Exploit

| Term | Meaning | Tools |
|---|---|---|
| **Scan** | Probe a target for open ports, services, versions | Nmap |
| **Enumerate** | Gather detailed info from a service (users, shares, dirs) | enum4linux, gobuster, smbclient, nikto |
| **Search** | Look up known exploits for a version | searchsploit, exploit-db.com |
| **Exploit** | Actually use a vulnerability to gain access | Metasploit, manual PoC |

**Example workflow:**
1. **Scan** port 21 → find vsftpd 2.3.4
2. **Search** `searchsploit vsftpd 2.3.4` → find backdoor exploit
3. **Exploit** it → get shell

## TCP vs UDP — Final Reference

| Feature | TCP | UDP |
|---|---|---|
| Connection | Yes (3-way handshake) | No |
| Reliable | Yes | No |
| Speed | Slower | Faster |
| Use cases | HTTP, SSH, FTP, SMB, RDP | DNS, DHCP, SNMP, streaming |

## Port States

| State | Meaning |
|---|---|
| **Open** | Service running, handshake works |
| **Closed** | No service, host sends RST |
| **Filtered** | No response — firewall dropping silently |

## The Four-Question Scan Workflow

When you find an open port:

1. **What service** is running?
2. **What version**?
3. Is there a **known exploit** for that version? (searchsploit)
4. Can I **read / write / execute** something on it?
