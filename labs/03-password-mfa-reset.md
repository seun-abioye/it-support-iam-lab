# Lab 03: Password and MFA resets, and self-service password reset (SSPR)

## Goal
Handle the two most common identity tickets on a service desk, a forgotten password and a lost MFA phone, and then cut those tickets down by setting up **self-service password reset (SSPR)** so users can fix a forgotten password themselves, safely.

## Why it matters
Password and MFA resets are the highest-volume identity tickets. They are also the main way attackers use the service desk: they call pretending to be a user and ask for a reset. I did manual resets every day at Computershare. In this lab I focus on the parts that were new to me: licensing, configuring SSPR as a policy, piloting it, and proving it worked in the audit logs.

---

## Part A: Verify identity before any reset

**Why:** a password reset hands someone the keys to an account. If the person asking isn't the real user, the reset *is* the breach.

What I did on a service desk: confirm the username, then ask for the user's **manager's name and date of birth**.

How I would make that stronger, based on what I've learned:
- **Call back** on the number held in the directory or HR system, never a number the caller gives you
- Send a **verification code to a device already registered** to the user
- Treat urgency or pressure ("I'm the director, I need this now") as a **social-engineering warning sign**: don't reset, escalate
- My fraud work at Lloyds taught me the same lesson: personal details like date of birth can be found or stolen, so check something the attacker doesn't have, like the registered device

## Part B: Admin reset and lost MFA device (quick review)

**Why compressed:** I did these daily at Computershare, so here I only reviewed where the controls sit in Entra ID.

*Users → Alex Morgan → Authentication methods* has everything for these tickets in one place:
- **Reset password**: issues a temporary password the user must change at next sign-in
- **Require re-register multifactor authentication**: for a lost or replaced phone, the user sets MFA up again at next sign-in
- **Revoke sessions**: signs the user out everywhere, in case the old phone or session is in the wrong hands

![Alex Morgan's authentication methods page, showing Reset password, Require re-register MFA and Revoke sessions](images/03-auth-methods.png)

---

## Part C: Licensing with a group

**Why:** SSPR for cloud users, and the later labs (Conditional Access, PIM, access reviews), need Microsoft Entra ID P1/P2. I started a 30-day **Entra ID P2 trial**.

Instead of licensing each user, I created a security group **`SG-Lab-Licensed`** (Alex Morgan, Jamie Clarke, Sam Patel, Lab Admin) and assigned the P2 licence **to the group**.

**Why a group:** the licence follows group membership. Joiners get it automatically when they're added, and leavers release it when they're removed. No forgotten licences and no paying for people who have left. It ties licensing into the joiner/mover/leaver process from [Lab 02](02-joiner-mover-leaver.md).

Things I found:
- Entra now sends you to the **Microsoft 365 admin center** to add or remove group licence assignments (*Billing → Licenses → Microsoft Entra ID P2 → Assign licenses → pick the group*). The Entra page only displays them.
- Each user needs a **usage location** before a licence can apply, because what Microsoft can offer differs by country.
- I did this as **Lab Admin (User Administrator)**, not Global Admin. Least privilege again.

![Microsoft Entra ID P2 showing 4 of 100 licences assigned through the group](images/03-group-licensing.png)

---

## Part D: Self-service password reset (SSPR)

### Step 1: Create a pilot group
`SG-SSPR-Pilot` (Security, Assigned) with **Jamie Clarke** only.

**Why:** you never switch a new policy on for everyone on day one. Pilot it on a few people, fix any problems, then roll it out.

### Step 2: Turn SSPR on for the pilot group
*Entra → Password reset → Properties → Self service password reset enabled: **Selected** → SG-SSPR-Pilot → Save*

**Why "Selected" and not "All":** if something is wrong, one person is affected, not the whole company.

This step needed **my main (Global Admin) account**. SSPR is a tenant-wide security policy, so User Administrator isn't allowed to change it.

### Step 3: Choose how users prove who they are
*Password reset → Authentication methods*: methods allowed include the **Microsoft Authenticator app**.

**Why:** this does the same job as the identity checks in Part A, except the system does it and can't be talked round by a convincing caller. In production I would require **two methods**.

### Step 4: Make users register in advance
*Password reset → Registration*: **Require users to register when signing in: Yes**, re-confirm every **180 days** (both are Microsoft's defaults, so Save stays greyed out).

**Why:** SSPR only works if the user set up their methods *before* they got locked out. Forcing registration at sign-in means nobody finds out on the day they need it.

The same page notes that **admins always have SSPR and must use two methods**, because admin accounts are the ones attackers want most.

![Password reset registration settings](images/03-sspr-registration.png)

### Step 5: Jamie registers
As an admin I reset Jamie's password once to get a temporary one. In an **InPrivate window** (to keep Jamie's sign-in separate from my admin session) I signed in as Jamie at `aka.ms/mysecurityinfo`, set a new password and registered **Microsoft Authenticator**.

![Jamie's Security info page showing a password and Microsoft Authenticator registered](images/03-sspr-jamie-registered.png)

### Step 6: Jamie "forgets" their password
Signed out, went to [aka.ms/sspr](https://aka.ms/sspr), entered Jamie's username, approved the Authenticator prompt and set a new password. **No ticket, no phone call, no service desk.**

### Step 7: Prove it in the audit log
*Users → Jamie Clarke → Audit logs*: **Self-service password reset flow activity progress**, Status **success**, Status reason **"User successfully reset password"**.

**Why:** if someone says *"I didn't change my password"*, or security is investigating a possible account takeover, this is where you prove who did what and when. It's also the evidence that the pilot worked before rolling it out further.

![Audit log details showing the successful self-service password reset](images/03-sspr-audit-log.png)

---

## Troubleshooting: "password reset isn't properly set up for your organization"

| | |
|---|---|
| **Symptom** | Jamie went to aka.ms/sspr and got *"You can't reset your own password because password reset isn't properly set up for your organization."* |
| **What I checked** | Reopened *Password reset → Properties*. It *looked* right (Selected, SG-SSPR-Pilot), but **Save was still active**, so the change had never been saved |
| **Root cause** | The SSPR policy was not saved, so SSPR was still off for the tenant |
| **Fix** | Saved the setting, confirmed the authentication methods, waited a few minutes and tried again. The reset then worked |
| **Lesson** | After changing a policy, refresh the page and confirm the change actually stuck before telling anyone it's done |

---

## How I verified it
- [x] P2 licence assigned through a group: 4/100 assigned
- [x] SSPR enabled for the pilot group only
- [x] Jamie registered Microsoft Authenticator
- [x] Jamie reset their own password through aka.ms/sspr
- [x] The reset appears in the audit log as a success

## What I learned
- Identity checks should rely on what an attacker doesn't have, like a registered device, not just personal details.
- Pilot policies on a small group, and confirm a change actually saved before calling it done.
- Group-based licensing and SSPR remove whole categories of manual tickets; the audit log is the proof.

## Interview talking points
- "I did password and MFA resets at Computershare. The step I never skip is identity verification, and I'd strengthen it with call-backs to the number on file or a code to a registered device."
- "My fraud background at Lloyds made me alert to social engineering. A caller rushing you to reset is a red flag."
- "I piloted SSPR on a security group, tested the full user journey as the user, and confirmed it in the audit logs before any wider rollout."
- "I used group-based licensing, so licences follow group membership and leavers release them automatically."
- "When SSPR first failed, I traced it to a policy change that hadn't saved. Now I always confirm a change after a refresh."
