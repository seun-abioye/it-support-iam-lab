# Lab 05: Conditional Access, require MFA

## Goal
Replace security defaults with a Conditional Access policy that requires MFA, test it safely before it affects anyone, then switch it on.

## Why it matters
Conditional Access appears in most IAM job descriptions, and it's behind many service desk tickets: *"it keeps asking me for MFA"* or *"I'm blocked from signing in"*. A policy is an **if → then** rule: **if** this user, app, device or location, **then** grant with MFA, or block. It's how organisations put **Zero Trust** into practice: every sign-in is verified, and nothing is trusted just because it's on the office network.

---

## Step 1: Turn off security defaults
*Entra ID → Overview → Properties → Manage security defaults → Disabled*

**Why:** security defaults are Microsoft's one-size-fits-all MFA switch. Conditional Access replaces them with rules you control, and the two can't run together. In production the CA policy would be ready to switch on straight away, so there's no gap without MFA.

## Step 2: Create the policy in report-only mode
*Conditional Access → Policies → New policy*

| Setting | Value | Why |
|---|---|---|
| Name | `CA01 - Require MFA for all users` | A numbered naming convention keeps policies easy to audit |
| Users | Include **All users**; exclude **Break Glass 01** and the tenant owner account | The break-glass account must never be locked out by a policy mistake |
| Target resources | **All resources** | MFA everywhere, not just on chosen apps |
| Grant | **Require multifactor authentication** | The control itself |
| Enable policy | **Report-only** | Logs what *would* happen without affecting anyone |

**Note on the exclusions:** in a real company only break-glass accounts are excluded. Admins get *stricter* MFA, not none. I excluded the owner account here only because it's a personal Microsoft account in a test tenant, and tested the policy on the test users instead.

![CA01 settings: all users with exclusions, all resources, require MFA, report-only](images/05-policy-assignments.png)

## Step 3: Test with What If
*Conditional Access → Policies → What If*: simulate a sign-in (user, app, device platform, client app) without anyone actually signing in.

**Alex Morgan** (Office 365, Windows, browser): CA01 **applies**, so Alex would be asked for MFA.

![What If for Alex Morgan: CA01 applies, require MFA, report-only](images/05-what-if.png)

**Break Glass 01** (same simulated sign-in): **0 policies apply**, so the emergency account still gets in even if a policy goes wrong.

![What If for Break Glass 01: no policies apply](images/05-what-if-breakglass.png)

**Why:** a policy switched straight to On can lock out a whole organisation in seconds. Report-only plus What If proves who the policy hits first. On a service desk, What If also answers *"why is this user being blocked?"* without needing the user on the phone.

## Step 4: Switch it on
*CA01 → Enable policy: **On** → Save*. Save then greyed out, which confirms the change stuck (the lesson from [Lab 03](03-password-mfa-reset.md)).

![CA01 enabled: On, Save greyed out](images/05-policy-on.png)

---

## How I verified it
- [x] What If: CA01 applies to a standard user (Alex Morgan)
- [x] What If: no policy applies to the break-glass account
- [x] Policy switched from Report-only to On and the change saved

## What I learned
- Test Conditional Access in report-only mode and with What If before switching it on.
- Always exclude break-glass accounts, and only those, in production.
- What If explains blocked sign-ins without the user on the phone.

## Interview talking points
- "I replaced security defaults with a Conditional Access policy requiring MFA, ran it in report-only mode, and used What If to prove it applied to users but not to the break-glass account before switching it on."
- "If a user is blocked, I check their sign-in log's Conditional Access details, or run What If, to see which policy applied and why."
- "Conditional Access is Zero Trust in practice: verify every sign-in, don't trust the network."
