# Lab 02: Joiner / mover / leaver

**Status:** ✅ Done (7 December 2026)
**Skills shown:** user lifecycle management (joiner / mover / leaver) · group-based access · least privilege and permission creep · secure offboarding · sign-in log troubleshooting · PowerShell automation with Microsoft Graph

> **In one sentence:** I took a user through their whole working life (new starter in Finance, move to Sales, leaver), proved each stage from both the user's and the admin's side, then automated the joiner and leaver steps with PowerShell scripts.

---

## Why this lab matters
Joiner / mover / leaver (**JML**) covers the three moments when someone's access must change:

| Stage | What must happen | What goes wrong if it's missed |
|---|---|---|
| **Joiner** | Right account, right access, on day one | Lost productivity, or too much access from the start |
| **Mover** | New access added **and old access removed** | **Permission creep**: people collect access they no longer need |
| **Leaver** | All access cut, quickly and completely | An ex-employee, or an attacker using their account, can still get in |

JML requests are among the most common service desk tickets. I handled them in Active Directory at Computershare; this lab does the same lifecycle in Microsoft Entra ID.

**Free-tenant note:** this tenant has no Microsoft 365 licences, so licence assignment is skipped. I still set **usage location**, which Microsoft requires before any licence can be assigned.

---

## Setup: two security groups

**What I did:** I created `SG-Finance` and `SG-Sales` as **Security** groups with **Assigned** membership.

**Why:** access is given to **groups**, not to individuals. A Finance starter joins `SG-Finance` and gets everything Finance needs in one step; a move to Sales is a group swap, not twenty separate permission changes. *"Who has Finance access?"* is answered by looking at one group's member list.

- **Security group** vs **Microsoft 365 group:** security groups **grant access** (apps, files, policies); Microsoft 365 groups are for **collaboration** (shared mailbox, Teams).
- **Assigned** means an admin adds members. **Dynamic** groups add people automatically from a rule such as *Department = Finance* (needs Entra ID P1).
- The `SG-` prefix is a **naming convention**, so anyone can tell what a group is for at a glance.

---

## Part A: Joiner (Taylor Joiner, Finance Assistant)

**What I did:**
1. Created **Taylor Joiner** with job title *Finance Assistant*, department *Finance* and usage location *United Kingdom*, with an auto-generated temporary password.
2. Added Taylor to **SG-Finance**.
3. Signed in **as Taylor** in a private window: changed the temporary password and registered MFA.

**Why each part matters:**
- **Accurate HR details** feed the address book, dynamic groups and licensing.
- **A temporary password that must be changed** at first sign-in means the admin never knows the user's real password.
- **Group membership** gives Taylor all Finance access at once.
- **Signing in as the user** proves the account works, and MFA registration (required by security defaults) is part of a real first morning.

**Proof, from Taylor's own view** (*My Groups*): SG-Finance only.

![Joiner: Taylor belongs to SG-Finance](images/02-joiner-mygroups.png)

---

## Part B: Mover (Finance → Sales)

**What I did:**
1. Updated Taylor's job title to *Sales Executive* and department to *Sales*.
2. **Removed** Taylor from SG-Finance.
3. **Added** Taylor to SG-Sales.

**Why:** the classic mistake is adding the new access and **forgetting to remove the old**. After a few moves, a Sales employee can still open Finance data. That's **permission creep**:
- **Security risk:** a compromised account exposes more data than it should.
- **Audit risk:** regulators and auditors check that access matches the **current** role. Least privilege applies when people move, not only when they join.

**Proof, from Taylor's view after the move:** SG-Sales only, with SG-Finance gone.

![Mover: Taylor now belongs to SG-Sales only](images/02-mover-mygroups.png)

---

## Part C: Leaver

**What I did:**
1. **Blocked sign-in** (untick *Account enabled*).
2. **Revoked sessions.**
3. **Removed** Taylor from SG-Sales.
4. Tested sign-in as Taylor, then checked the **sign-in logs**.

**Why the order matters:**

| Step | Why |
|---|---|
| Block sign-in | Stops **new** sign-ins immediately |
| Revoke sessions | Blocking does **not** end sessions already open; revoking invalidates them and their "stay signed in" tokens |
| Reset the password | Extra protection in case the account is ever re-enabled by mistake |
| Remove groups (and licences) | The account holds no access even if restored; licences are freed |
| Delete later | Organisations usually keep a disabled account for a retention period (often 30–90 days) |

**What I found along the way:**
- **The portal will not reset a disabled user's password:** *"you cannot reset this user's password because… their account has been disabled."* In the portal, the order has to be **reset the password first, then block sign-in, then revoke sessions straight away**. A script avoids the problem by doing everything in seconds.
- **An already-open page can keep working briefly** after the account is blocked, because the browser still holds a valid access token (typically up to an hour). That's why revoking sessions straight after blocking matters, and why offboarding is timed for when the person leaves.

**Proof, from the user's side:** sign-in refused.

![Leaver: Taylor's account is locked](images/02-leaver-locked.png)

**Proof, from the admin's side:** the sign-in log records the failure with **error 50057, "The user account is disabled."**

![Leaver: sign-in log shows error 50057](images/02-leaver-signin-log.png)

**Service desk link:** the sign-in log error code tells you immediately what kind of "I can't log in" call it is. For example, **50057** means the account is disabled (a leaver, or disabled by mistake), and **50053** means it's locked after too many wrong passwords.

---

## Part D: Automating JML with PowerShell

**Why:** 12 clicks for one leaver is fine. Fifteen leavers after a restructure, or thirty new starters on a Monday, is slow and error-prone, and one missed step leaves permission creep or an open account. A script does **the same steps in the same order every time**, in seconds.

Both scripts run in **Azure Cloud Shell** and call the **Microsoft Graph API** through `Invoke-AzRestMethod`, reusing the Cloud Shell sign-in (no extra sign-in or device code).

### Joiner script: [`new-starter.ps1`](../scripts/new-starter.ps1)
- Looks up the group **first**, so nothing is created if the group name is wrong.
- Generates a random temporary password with *change at next sign-in*.
- Creates the user with job title, department and usage location, then adds them to the group.

```powershell
./new-starter.ps1 -DisplayName "Riley Hughes" -Alias "riley.hughes" -Department "Sales" -JobTitle "Sales Executive" -GroupName "SG-Sales"
```
![Joiner script output (temporary password hidden)](images/02-script-joiner.png)

Verified in the portal: Riley Hughes now exists.

![Riley Hughes in the user list](images/02-script-joiner-portal.png)

### Leaver script: [`leaver.ps1`](../scripts/leaver.ps1)
- Blocks sign-in, revokes sessions, then removes every **assigned** group membership. Dynamic groups are skipped, because their rules control membership.
- Reminds the admin of the manual follow-ups: licences, mailbox and the ticket record.

```powershell
./leaver.ps1 -Alias "riley.hughes"
```
![Leaver script output](images/02-script-leaver.png)

**Good practice I followed:** temporary passwords go to the user through an **approved channel**, never into a ticket, an email thread or a screenshot. The password in the joiner output is hidden.

**Cloud Shell note:** sessions without a storage account are temporary, so uploaded files vanish when the session ends. Real teams keep scripts in a **Git repository** (like this one), where they're saved, version-controlled and reviewed.

---

## What I learned
- Grant access through groups, not individuals, so movers lose old access instead of piling it up.
- Offboarding order matters: reset the password first, then block sign-in and revoke sessions, because existing tokens keep working.
- The sign-in log proves a leaver is locked out (error 50057).

## Interview talking points
- "At Computershare I handled joiner/mover/leaver changes in Active Directory. In this lab I ran the same lifecycle in Entra ID, granting access through security groups rather than individual permissions."
- "For a mover I remove the old access as well as adding the new, and check the user only has the new group. Otherwise permission creep builds up."
- "For a leaver I block sign-in, then revoke sessions, because blocking alone doesn't end sessions that are already open. I confirm it in the sign-in logs: error 50057 means the account is disabled."
- "The portal won't reset a disabled user's password, so I reset first and disable straight after, or use a script that does it all in seconds."
- "I wrote PowerShell scripts that call Microsoft Graph to onboard and offboard users the same way every time, including hiding temporary passwords from logs and screenshots."
