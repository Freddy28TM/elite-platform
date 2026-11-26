---
title: Lab Zero - Build the Rocky Linux 10 Practice VM
status: draft
level: beginner
time: 60 min
created: 2026-11-25
prerequisites: []
tools: [virt-install, virsh, virt-manager, qemu]
lab-safe: yes
---

# Lab Zero: Build the Rocky Linux 10 Practice VM

> Modules 01 to 03 work on Parrot. From Module 04 on (users, SELinux, firewalld, dnf, LVM) you need a RHEL-family system, because those behave differently on Debian. This guide builds one: **Rocky Linux 10**, a free rebuild of RHEL 10, which is what the current RHCSA exam is based on.

## 1. Concept

A **virtual machine** is a computer simulated by software. You can break it, snapshot it, and roll it back in seconds. Here: **KVM/QEMU** is the engine, **libvirt** manages it, `virsh` and `virt-install` are the command-line tools, and `virt-manager` is the optional window.

## 2. Why it matters

- The exam uses RHEL; Rocky behaves the same for everything we practice.
- Snapshots make practice safe: you can wreck the boot loader on purpose and return in a minute.
- Defender and attacker labs later reuse this skill (isolated VMs on a private network).

## 3. Before you start

Check these on your Parrot host (your values will differ; the last section of this guide shows the ones from the author's machine):

```bash
grep -Ec '(vmx|svm)' /proc/cpuinfo          # must be 1 or more: hardware virtualization on
/lib64/ld-linux-x86-64.so.2 --help | grep 'x86-64-v3'   # must say (supported, searched)
which virsh virt-install qemu-system-x86_64 virt-manager
id -nG | tr ' ' '\n' | grep -E 'libvirt|kvm'
df -h /data | tail -1                        # need about 35 GB free
free -h | head -2                            # need about 3 GB free for the VM
```

**Why the v3 check matters:** Rocky and RHEL 10 require the x86-64-v3 CPU baseline (AVX, AVX2, BMI1/2, FMA). The VM must be told to use your real CPU model, with `--cpu host-passthrough`. Without it the guest panics at boot with `Attempted to kill init! exitcode=0x00007f00` (Red Hat article: access.redhat.com/solutions/7122807).

Missing pieces on Parrot/Debian:

```bash
sudo apt install qemu-system-x86 libvirt-daemon-system libvirt-clients virtinst virt-manager ovmf
sudo usermod -aG libvirt,kvm "$USER"      # then log out and back in
```

`virt-install` comes from the **virtinst** package.

Make the commands talk to the system instance, every session (add it to `~/.bashrc` to keep it):

```bash
export LIBVIRT_DEFAULT_URI=qemu:///system
virsh list --all           # should work without sudo and show an empty table
```

## 4. Download and verify the ISO

Use the minimal ISO (about 1.5 GiB) from a Rocky mirror. The download page and mirror list are at rockylinux.org; the file name looks like `Rocky-10.N-x86_64-minimal.iso` (check the current N). On a slow connection use a resumable download:

```bash
mkdir -p /data/vm-images/isos /data/vm-images/libvirt
cd /data/vm-images/isos
wget -c https://mirrors.mit.edu/rocky/10/isos/x86_64/Rocky-10.3-x86_64-minimal.iso
wget -c https://mirrors.mit.edu/rocky/10/isos/x86_64/Rocky-10.3-x86_64-minimal.iso.CHECKSUM
sha256sum -c Rocky-10.3-x86_64-minimal.iso.CHECKSUM --ignore-missing
```

You must see `Rocky-10.3-x86_64-minimal.iso: OK`. If it says FAILED, delete the file and download again. **Never install from an ISO whose checksum fails.** (Checksum files are normally also signed; verifying the signature is an extra step you can do later.)

## 5. Create the VM

First find the right OS label for your installed `osinfo` database:

```bash
osinfo-query os | grep -i -E 'rocky|rhel10'
```

Use the newest `rocky10...` id it lists (if none, use `rhel10-unknown` or `linux2022`; the label only tunes defaults). Then:

```bash
virt-install \
  --name rhcsa-lab \
  --memory 3072 --vcpus 2 \
  --cpu host-passthrough \
  --disk path=/data/vm-images/libvirt/rhcsa-lab.qcow2,size=30,format=qcow2,bus=virtio \
  --cdrom /data/vm-images/isos/Rocky-10.3-x86_64-minimal.iso \
  --os-variant rhel10.0 \
  --network network=default,model=virtio \
  --graphics spice \
  --boot hd,cdrom
```

Design choices, and why:

| Choice | Reason |
|--------|--------|
| 2 vCPU, 3 GB RAM | Enough for every module; leaves room for Parrot on a 14 GB machine |
| 30 GB qcow2 on `/data` | Keeps the small root partition free; thin-provisioned |
| BIOS firmware (default) | Internal `virsh snapshot-create-as` works; UEFI needs more steps |
| NAT `default` network | Guest can reach the internet; not exposed to your LAN |
| No extra disks now | Module 09 adds them with `virsh attach-disk` |

If the VM refuses to start because of the `default` network: `virsh net-start default && virsh net-autostart default`. If you get a permission error opening the disk or ISO, check every directory on the way with `namei -l /data/vm-images/libvirt/rhcsa-lab.qcow2`.

## 6. Install Rocky (in the installer window)

1. Language, then **Installation Destination**: select the disk, automatic partitioning is fine for now.
2. **Network & Host Name**: switch Ethernet on; set host name `rhcsa-lab.localdomain`.
3. **Root password**: set a lab-only password (not one you use anywhere else). Allow root SSH login is not needed.
4. **User creation**: create user `student`, tick "Make this user administrator" (adds to group `wheel`), set a lab password.
5. Software selection: **Minimal Install**. Click Begin Installation, then Reboot.

Log in as `student`. You now have a clean RHEL-family system.

## 7. First boot checks and basic tools

```bash
cat /etc/os-release | head -3
uname -r
ip -br a
sudo dnf install -y vim-enhanced bash-completion man-db tar bzip2 policycoreutils-python-utils
getenforce          # should print Enforcing
```

Find the VM's IP address (`ip -br a`) and from Parrot you can `ssh student@THAT_IP`, which is much more comfortable than the console. This is also your first SSH practice.

## 8. Snapshots (your undo button)

On the Parrot host, with the VM **shut down** (`sudo poweroff` inside it):

```bash
virsh snapshot-create-as rhcsa-lab clean-install "fresh Rocky 10 minimal"
virsh snapshot-list rhcsa-lab
# later, to roll back:
virsh snapshot-revert rhcsa-lab clean-install
```

Take another snapshot before every risky module (storage, SELinux, boot recovery).

Everyday controls:

```bash
virsh start rhcsa-lab
virsh shutdown rhcsa-lab        # polite
virsh destroy rhcsa-lab         # pull the plug (not "delete")
virsh console rhcsa-lab         # text console; leave with Ctrl+]
virt-manager                    # window with graphical console
```

## 9. Verification

- [ ] The checksum printed `OK`.
- [ ] The VM boots to a login prompt (no kernel panic).
- [ ] `getenforce` prints `Enforcing` and `sudo whoami` prints `root`.
- [ ] I can `ssh student@IP` from Parrot.
- [ ] `virsh snapshot-list rhcsa-lab` shows `clean-install`.

## 10. Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Kernel panic `Attempted to kill init` at boot | CPU model below x86-64-v3 | Recreate with `--cpu host-passthrough`; check the host with the v3 test |
| `Permission denied` on the qcow2 or ISO | libvirt (qemu) user cannot traverse a directory | `namei -l PATH`; fix permissions on the path |
| `error: failed to connect to the hypervisor` | Wrong URI or service down | `export LIBVIRT_DEFAULT_URI=qemu:///system`; `sudo systemctl enable --now libvirtd` |
| `virt-install: command not found` | Package missing | `sudo apt install virtinst` |
| Download resets | Unstable connection | `wget -c` repeats safely |
| `--os-variant` error | Name not in your osinfo DB | Use the output of `osinfo-query os`, or `linux2022` |

## 11. Ethics and safety note

The VM is yours; keep it on the NAT network. Do not bridge it onto a shared network and do not run attack tools from it against anything outside your lab. Use lab-only passwords, never reused ones.

## 12. Optional: real RHEL

Red Hat offers a no-cost developer subscription for individuals at developers.redhat.com. Read the current terms yourself before relying on it. Rocky Linux is enough for everything in this course.

## 13. Documentation

Record in `notes/lesson-notes.md`: the exact `virt-install` command you ran, the IP of the VM, and the snapshot name. Then commit:

```bash
git add -A && git commit -m "rhcsa: lab zero (rocky 10 vm) done"
```

## Reference values from the author's machine

AMD Ryzen 7 PRO 4750U (virtualization flags found: 16), 14 GiB RAM, `/data` with 371 GB free; `virt-manager`, `virsh`, and `qemu-system-x86_64` were already installed. The 3 GB VM leaves enough memory for Parrot.
