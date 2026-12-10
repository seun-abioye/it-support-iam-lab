# Lab 08: Identity governance, PIM, access reviews and access packages

## Goal
Make admin access just-in-time with PIM, run an access review, and build a self-service access package with approval and expiry.

## Why it matters
Governance answers "who has access, should they still have it, and who approved it?", which auditors and security teams ask constantly. This is the heart of IAM work. (SC-300 area 4.)

## What you need
- **Entra ID P2** (or the P2 / Entra ID Governance trial)
- Test users from earlier labs; Priya Shah (Helpdesk Administrator) from Lab 04

## Part A: Privileged Identity Management (PIM) ✅ Done

**Scenario:** Priya (service desk, Helpdesk Administrator from [Lab 04](04-groups-access.md)) sometimes needs to create accounts. Instead of giving her **User Administrator** permanently, she is made **eligible** for it and must ask each time.

**Why:** a permanent admin role means a stolen account gets admin rights immediately, at any time of day. With PIM nobody holds standing admin rights: access is switched on only when needed, approved by a second person, time-limited and logged.

### Step 1: Role settings for User Administrator
*PIM → Microsoft Entra roles → Roles → User Administrator → Settings → Edit*:
- Activation maximum duration: **2 hours** (a stolen account only gets a short window)
- On activation require: **Azure MFA**
- Require **justification** and **ticket information** (every admin session ties back to a ticket)
- **Require approval to activate**, approver: the tenant owner (one stolen account can't grant itself admin rights)

![User Administrator PIM role settings](images/08-pim-role-settings.png)

### Step 2: Make Priya eligible, not active
*Assignments → Add assignments → Priya Shah*, type **Eligible**, ending after one month.

![Priya eligible for User Administrator](images/08-pim-eligible.png)

**Before activation**, Priya's *Create new user* option was still greyed out: being eligible gives no rights at all.

![Before activation: Create new user greyed out](images/08-before-activation.png)

### Step 3: Priya activates, the owner approves
As Priya: *PIM → My roles → User Administrator → Activate*, reason *"Create account for new starter"*, ticket **INC0012345**. The request went to **Pending approval**.

![Activation request pending approval](images/08-pim-pending.png)

As the tenant owner: *PIM → Approve requests* → approved with a justification referencing the ticket.

![Approving Priya's request](images/08-pim-approve.png)

### Step 4: Access works, and it's audited
After signing in again, Priya could open **Create new user**.

![After approval: Create new user available](images/08-after-activation.png)

The PIM audit log recorded *"Add member to role request approved (PIM activation)"*, status **success**, reason **"Regarding INC0012345"**.

![PIM audit log entry for the approved activation](images/08-pim-audit.png)

| Stage | Create new user |
|---|---|
| Eligible only | ❌ Greyed out |
| After request + approval | ✅ Available |

## Part B: Access review *(to do)*
1. *Identity Governance → Access reviews → New access review*
2. Review type: **Teams + Groups** → `SG-Sales`
3. Reviewers: **Group owner(s)** (or yourself), fallback reviewer: your admin
4. Recurrence: one-time, duration 3 days
5. Upon completion: **Auto apply results**; if reviewers don't respond: **Remove access**
6. Turn on **decision helpers** (recommendations based on last sign-in)
7. As the reviewer, go to [myaccess.microsoft.com](https://myaccess.microsoft.com) → Access reviews → **Approve** one member, **Deny** another
8. After the review ends (or *Stop* it early), check that the denied user was removed from `SG-Sales`

## Part C: Entitlement management access package *(to do)*
1. *Identity Governance → Entitlement management → Catalogs → New catalog* `Sales resources`; add `SG-Sales` and the Lab 07 app as resources
2. *Access packages → New access package* `Sales starter pack`:
   - Resources: `SG-Sales` (Member), the app
   - Policy: **For users in your directory**, specific group allowed to request, e.g. `All test users`
   - **Require approval**: approver = manager or your admin; require justification
   - **Expiration**: 30 days
3. As jamie.test, go to [myaccess.microsoft.com](https://myaccess.microsoft.com) → request the package
4. Approve as admin, then confirm jamie.test is now in `SG-Sales` and assigned to the app

## How I verified it
- [x] Priya couldn't create users until the role was activated and approved
- [x] PIM audit shows the approved activation with the ticket reference
- [ ] Access review removed the denied user automatically
- [ ] Access package request → approval → group + app access granted, with an end date

## What I learned
- Eligible is not access: no rights until the role is activated.
- Approval, MFA, a ticket and a time limit turn admin rights into a controlled, short-lived event.
- The audit log answers who had admin rights, when, why and who approved it.

## Interview talking points
- "With PIM nobody holds standing admin rights: they're eligible, activate for a couple of hours with MFA, a justification and approval, and it's all audited."
- "Access reviews stop access building up over time. Auto-apply means denied access is actually removed."
- "Access packages turn 'add me to these five things' tickets into one self-service request with approval and an expiry date."
