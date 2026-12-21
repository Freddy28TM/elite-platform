# Commands

```bash
mkdir -p ~/rhcsa-lab/perm01 && cd ~/rhcsa-lab/perm01
echo secret > a.txt && mkdir box && echo inside > box/b.txt
chmod 640 a.txt && stat -c '%a %A %n' a.txt
chmod u-r a.txt && cat a.txt          # 1. denied, even though you own it
chmod u+r a.txt
chmod 600 box && cat box/b.txt        # 2. denied: no x on the directory
chmod 300 box && ls box               # 3. denied: no r on the directory
cat box/b.txt                         # 4. works: x is enough if you know the name
chmod 700 box
chmod 444 box/b.txt && rm -f box/b.txt  # 5. works: deleting depends on the directory
```

Run as an ordinary user. Root bypasses most of these checks.
