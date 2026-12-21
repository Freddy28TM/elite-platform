# Module 11: Firewall and Security - Commands

Taken from the lessons, which explain each one.

## firewalld Zones, Services, and Rules

| Command | What it does |
|---------|--------------|
| `firewall-cmd --state` | Is it running? |
| `firewall-cmd --get-active-zones` | Zones in use |
| `firewall-cmd --list-all` | Rules in the default zone |
| `firewall-cmd --permanent --add-service=http` | Allow a service |
| `firewall-cmd --permanent --add-port=8080/tcp` | Allow a port |
| `firewall-cmd --permanent --remove-service=X` | Remove a rule |
| `firewall-cmd --permanent --zone=Z --add-source=CIDR` | Bind addresses to a zone |
| `firewall-cmd --reload` | Load the permanent rules |
| `firewall-cmd --runtime-to-permanent` | Save what is active |

Parrot and Debian users often see `ufw` instead. The ideas are the same, but the exam uses firewalld.
