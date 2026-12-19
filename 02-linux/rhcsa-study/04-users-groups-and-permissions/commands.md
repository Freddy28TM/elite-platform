# Module 04: Users, Groups, and Permissions - Commands

Taken from the lessons, which explain each one.

## Users, Groups, Password Aging, and sudo

| Command | What it does |
|---------|--------------|
| `useradd -u UID -G GROUP -s SHELL NAME` | Create a user |
| `passwd NAME` | Set a password |
| `usermod -aG GROUP NAME` | **Add** a supplementary group |
| `usermod -L NAME` / `-U` | Lock / unlock the password |
| `userdel -r NAME` | Delete a user and their home |
| `groupadd -g GID NAME` | Create a group |
| `chage -l NAME` | Show password aging |
| `chage -M 90 -W 7 NAME` | Expire after 90 days, warn 7 days before |
| `id NAME` | Show UID, GID, and groups |
| `su - NAME` | Switch user with a full login environment |
| `visudo -f FILE` | Edit a sudoers file with a syntax check |

`-a` in `usermod -aG` means append. **Without it, `-G` replaces every supplementary group**, which can remove someone from `wheel`.

## Permissions, Special Bits, umask, and ACLs

| Command | What it does |
|---------|--------------|
| `chmod 640 FILE` | Set an exact mode |
| `chmod u+x,o-r FILE` | Change selected bits |
| `chmod -R u=rwX,g=rX,o= DIR` | Recursive; capital `X` adds execute only to directories and files already executable |
| `chown USER:GROUP FILE` | Change owner and group |
| `umask 027` | Remove these bits from new files |
| `setfacl -m u:alice:rw FILE` | Add an ACL entry |
| `setfacl -m d:g:ops:rwx DIR` | Default ACL, inherited by new entries |
| `setfacl -x u:alice FILE` / `-b` | Remove one entry / all entries |
| `getfacl FILE` | Show the ACL |
| `namei -l PATH` | Show permissions on every path component |

New files start from 666 and directories from 777; the umask bits are then removed. With `027`, files are 640 and directories 750.
