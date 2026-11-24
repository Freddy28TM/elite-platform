---
title: Burp Suite Basics - Intercept, Inspect, Replay
status: draft
level: beginner
time: 90 min
created: 2026-11-24
prerequisites: [03-networking/04-http-and-tls, 09-infrastructure/01-juice-shop-lab]
tools: [burpsuite, podman]
lab-safe: yes
---

# Burp Suite Basics: Intercept, Inspect, Replay

> After this lesson you can route a browser through Burp, read the requests it sends, change one and replay it, all against your own Juice Shop.

## 1. Concept

**Burp Suite** is an **intercepting proxy**: a program that sits between your browser and a website, so you can see, pause, change, and resend every request.

```text
browser  ->  Burp (127.0.0.1:8080)  ->  website
```

Burp Community Edition (free) is what ships on Parrot. The parts you need first:

| Tool | Job |
|------|-----|
| **Proxy: Intercept** | Pause each request so you can read or edit it before it goes on |
| **Proxy: HTTP history** | A log of every request and response that passed through |
| **Repeater** | Resend one request again and again, editing it each time |
| **Target / Scope** | Limits Burp to the sites you are allowed to test |

## 2. Why it matters

- **Defender's view:** if you can change a request in Burp, so can an attacker. Anything the browser enforces (hidden fields, disabled buttons, JavaScript checks) is not security. Only the server's checks count.
- **Attacker's view:** nearly all web bugs are found by changing a request and watching the response. Burp makes that fast and repeatable.

## 3. Essential commands and keys

| Action | How |
|--------|-----|
| Start Burp | `burpsuite` (accept the terms, choose a **temporary project**, use defaults) |
| Open Burp's built-in browser | Proxy tab, **Open browser** (already set up to use Burp) |
| Turn interception on or off | Proxy tab, Intercept toggle |
| Forward / Drop a paused request | **Forward** / **Drop** buttons |
| Send a request to Repeater | Right-click the request, **Send to Repeater** (or `Ctrl+R`) |
| Send the edited request | **Send** in Repeater (or `Ctrl+Space`) |

## 4. Demonstration

**Step 1. Start Juice Shop** (from the previous lab), local only:

```bash
podman run -d --rm --name juice-shop -p 127.0.0.1:3000:3000 docker.io/bkimminich/juice-shop
```

**Step 2. Start Burp and open its built-in browser.** In Burp: Proxy, Intercept off for now, **Open browser**. In that browser, go to `http://127.0.0.1:3000`.

Using Burp's own browser avoids two common stumbling blocks: installing Burp's certificate, and Firefox's default setting that *skips the proxy for localhost*.

**Step 3. Read the history.** Browse a few pages. In Burp, open Proxy, HTTP history. Click any row. Read the **Request** (method, path, headers, cookies) and the **Response** (status code, headers, body) in the lower panes. This is the same exchange you saw with `curl -v` in the networking lesson, now captured for you.

**Step 4. Intercept one request.** Turn Intercept **on**. In the browser, reload the page. The request freezes in Burp. Read it, then click **Forward**. Turn Intercept **off** again (it blocks everything while on).

**Step 5. Replay and edit.** In the shop, try to log in with a wrong password (use an email you made up). In HTTP history, find the `POST` login request. Right-click, **Send to Repeater**. In Repeater, change the password value, click **Send**, and watch the response change. You are now talking to the server directly, with no browser in the way.

**Step 6. Set the scope.** Target tab, Site map, right-click `http://127.0.0.1:3000`, **Add to scope**. Scope tells Burp which hosts are in play so you do not accidentally send things elsewhere.

## 5. Hands-on practice

1. Complete steps 1 to 6 above.
2. In HTTP history, filter to show only items in scope.
3. Find the request that loads the product list. Which path and which method does it use? What format is the response?
4. Send it to Repeater and send it three times. Are the responses identical?
5. Find a request that carries a **cookie** or an **Authorization** token (after logging in). Where does it appear? Write down the name of the header, not the secret value.
6. Write down one thing the **browser** prevents you from doing in the page, then find out whether the **server** also prevents it by sending the equivalent request from Repeater.
7. Stop Burp's interception, close Burp, and stop the container: `podman stop juice-shop`.

## 6. Verification

- [ ] I saw my own browsing in HTTP history.
- [ ] I intercepted, read, and forwarded a request.
- [ ] I replayed and edited a login request in Repeater.
- [ ] I set `http://127.0.0.1:3000` as the scope.
- [ ] I saved notes in `04-bug-bounty/study/02-Burp-Suite/labs/01-burp-basics.md`.

## 7. Check yourself

1. Why must Intercept be turned off when you are not actively editing?
2. What is Repeater for?
3. Why is "the button is disabled in the page" not a security control?
4. Why is it important to set scope in Burp when testing a real program?
5. Why does Firefox with a manual proxy often fail to show traffic to `127.0.0.1`?

## 8. Ethics and safety note

Only point Burp at **your own Juice Shop** in this lesson. On a real program, Burp must be limited to in-scope hosts, must respect the program's rate limit, and automated features (Scanner, Intruder at speed) may be forbidden by the policy. Captured traffic can contain session tokens: never commit Burp project files or HTTP logs from real targets to git. See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

```bash
mkdir -p 04-bug-bounty/study/02-Burp-Suite/labs && nano 04-bug-bounty/study/02-Burp-Suite/labs/01-burp-basics.md
git add -A && git commit -m "bugbounty: complete lesson burp basics"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Browser hangs on every page | Intercept is on | Turn Intercept off, or forward the pending request |
| No traffic appears in history | Browser is not using the proxy | Use Burp's built-in browser (**Open browser**) |
| Using Firefox: traffic to 127.0.0.1 missing | Firefox skips proxy for localhost by default | In Firefox network settings, empty the "No proxy for" box |
| HTTPS sites show certificate errors | Burp's CA is not trusted | Use the built-in browser, or install Burp's CA in your browser |
| `burpsuite: command not found` | Not installed | `sudo apt-get install -y burpsuite` |

## Further reading

- PortSwigger Web Security Academy (free): "Using Burp Suite" and the HTTP labs
- Burp's built-in Help

## Answers

1. Interception pauses every request. If you leave it on, the browser waits forever.
2. To resend a single request many times, editing it each time and reading the response, with no browser involved.
3. Because the user controls their own browser and requests; they can send anything the server will accept. Only the server's own checks are security.
4. To keep your traffic inside what you are authorized to test, and avoid touching out-of-scope hosts by accident.
5. Firefox's default "No proxy for" list includes `localhost` and `127.0.0.1`, so requests to them skip Burp.
