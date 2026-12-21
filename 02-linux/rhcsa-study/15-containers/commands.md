# Module 15: Containers - Commands

Taken from the lessons, which explain each one.

## Rootless Containers with Podman

| Command | What it does |
|---------|--------------|
| `podman pull IMAGE` | Download an image |
| `podman run -d --name N -p 8080:80 IMAGE` | Run in the background with a published port |
| `podman ps -a` | List containers |
| `podman logs N` | Show output |
| `podman exec -it N sh` | Open a shell inside |
| `podman stop N` / `rm N` | Stop / delete |
| `podman images` / `rmi` | List / delete images |
| `podman build -t NAME .` | Build from a `Containerfile` |
| `loginctl enable-linger USER` | Let user services run without a login |
