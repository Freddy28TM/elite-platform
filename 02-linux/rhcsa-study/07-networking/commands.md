# Module 07: Networking - Commands

Taken from the lessons, which explain each one.

## Network Configuration with nmcli, Hostnames, and Troubleshooting

| Command | What it does |
|---------|--------------|
| `nmcli device status` | Devices and their connections |
| `nmcli con show NAME` | One profile in detail |
| `nmcli con mod NAME KEY VALUE` | Change a saved profile |
| `nmcli con up NAME` | Apply it |
| `nmtui` | Text menus for the same job |
| `ip -br a` / `ip route` / `ip -6 route` | Addresses and routes |
| `ss -tulnp` | Listening ports and their programs |
| `hostnamectl set-hostname NAME` | Set the persistent hostname |
| `getent hosts NAME` | Resolve the way applications do |
| `ping -c 3 HOST` | Test reachability |
