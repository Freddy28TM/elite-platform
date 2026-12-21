---
title: Mobile Application Testing
status: draft
level: advanced
time: 120 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/03-Core-Vulnerabilities/01-access-control-and-idor]
tools: [adb, apktool, jadx, frida, mitmproxy]
lab-safe: yes
---

# Lesson 01: Mobile Application Testing

> After this lesson you can set up a mobile testing lab, inspect an app's traffic and storage, and know the top mobile bug classes — on apps you are allowed to test.

## 1. Concept

A mobile app is a client you can take apart. Testing has two halves: the **network** (the same API bugs as Stage 3–4, seen through a proxy) and the **device** (what the app stores, hardcodes, and trusts locally). The **OWASP Mobile Top 10** names the common failures: insecure data storage, weak cryptography, insecure communication, and so on.

## 2. Why it matters

- **Defender's view:** anything shipped in the app binary is public — secrets, endpoints, logic. Client-side checks are not security.
- **Attacker's view:** the API behind the app is often less hardened than the website, and the binary leaks how it works.

## 3. Essential tools

| Tool | Job |
|------|-----|
| `adb` | Talk to an Android device/emulator |
| `apktool` | Decode an APK's resources/manifest |
| `jadx` | Decompile to readable Java |
| `mitmproxy`/Burp | Intercept app traffic |
| `frida` | Hook functions at runtime (e.g. bypass a cert-pinning check in your own lab) |

## 4. Demonstration

*Use an app you built or an intentionally vulnerable one (e.g. OWASP's practice apps). Never decompile or MITM an app you aren't allowed to test.* Set up an Android emulator, then:

```bash
adb devices
adb shell pm list packages | grep your-app-name
adb pull /data/app/<path>/base.apk ./app.apk      # your debuggable test app
apktool d app.apk -o app-src
jadx -d app-decompiled app.apk
grep -rniE 'http://|api[_-]?key|secret|password' app-decompiled/sources | head
```

Static review finds hardcoded endpoints and keys. For traffic, route the emulator through Burp/mitmproxy and install the proxy CA; the app's API calls then appear in your history and are tested exactly like Stage 4.

## 5. Hands-on practice

1. Stand up an Android emulator and install a test/vulnerable app.
2. Decompile it and search for hardcoded URLs and secrets.
3. Proxy its traffic and identify the API endpoints.
4. Pick two Mobile Top 10 items and check the app against them.
5. **Detection pairing:** the API bugs surface server-side — reuse `07-blue-team/01-logging-fundamentals.md`.

## 6. Verification

- [ ] I decompiled a test app and read its manifest.
- [ ] I captured its API traffic through a proxy.
- [ ] I checked it against two Mobile Top 10 items.

## 7. Check yourself

1. Why is a secret in an app binary not secret?
2. What does cert pinning do, and why might you bypass it in your own lab?
3. Which mobile bugs are really just the API bugs from Stage 4?

## 8. Ethics and safety note

Decompiling or intercepting an app you don't own may breach its terms or the law and is usually out of scope unless the program lists the app. Test only apps you built or intentionally vulnerable practice apps. Secrets you extract are reported, never used.

## 9. Documentation

Save findings to `Labs/09-mobile/` (local). Commit:

```bash
git add -A && git commit -m "bugbounty: complete C.09 lesson 01 (mobile)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| No app traffic in proxy | CA not trusted / pinning | Install the CA; for pinning use frida on your test app |
| `adb` sees nothing | USB debugging off / no emulator | Start the emulator; enable debugging |

## Further reading

- OWASP Mobile Top 10; OWASP MASTG (Mobile Application Security Testing Guide)

## Answers

1. The binary is distributed to everyone; anyone can decompile and read it.
2. It makes the app accept only a specific server certificate; bypassing it in your own lab lets you inspect the app's own traffic.
3. Broken object/function authorization, mass assignment, and injection against the backend API.
