# Lab 08: Identity governance, PIM, access reviews and access packages

## Goal
Make admin access just-in-time with PIM, run an access review, and build a self-service access package with approval and expiry.

## Why it matters
Governance answers "who has access, should they still have it, and who approved it?", which auditors and security teams ask constantly. This is the heart of IAM work. (SC-300 area 4.)

## What you need
- **Entra ID P2** (or the P2 / Entra ID Governance trial)
- Test users from earlier labs; `helpdesk.test` from lab 04

## Part A: Privileged Identity Management (PIM)
1. *Identity Governance → Privileged Identity Management → Microsoft Entra roles → Roles → **User Administrator***
2. *Role settings → Edit*:
   - Activation maximum duration: **2 hours**
   - On activation require: **Azure MFA**, **justification**, **ticket information**
   - **Require approval to activate**, approver: your admin account
3. *Assignments → Add assignments →* `helpdesk.test`, type **Eligible**, end date in 1 month
4. Sign in as helpdesk.test → *PIM → My roles → Activate* User Administrator, enter a justification and a fake ticket number
5. Approve the request as admin (*PIM → Approve requests*)
6. As helpdesk.test, create a user (works now), then wait for expiry or deactivate
7. *PIM → Resource audit / My audit* shows the full history

## Part B: Access review
1. *Identity Governance → Access reviews → New access review*
2. Review type: **Teams + Groups** → `SG-Sales`
3. Reviewers: **Group owner(s)** (or yourself), fallback reviewer: your admin
4. Recurrence: one-time, duration 3 days
5. Upon completion: **Auto apply results**; if reviewers don't respond: **Remove access**
6. Turn on **decision helpers** (recommendations based on last sign-in)
7. As the reviewer, go to [myaccess.microsoft.com](https://myaccess.microsoft.com) → Access reviews → **Approve** one member, **Deny** another
8. After the review ends (or *Stop* it early), check that the denied user was removed from `SG-Sales`

## Part C: Entitlement management access package
1. *Identity Governance → Entitlement management → Catalogs → New catalog* `Sales resources`; add `SG-Sales` and the Lab 07 app as resources
2. *Access packages → New access package* `Sales starter pack`:
   - Resources: `SG-Sales` (Member), the app
   - Policy: **For users in your directory**, specific group allowed to request, e.g. `All test users`
   - **Require approval**: approver = manager or your admin; require justification
   - **Expiration**: 30 days
3. As jamie.test, go to [myaccess.microsoft.com](https://myaccess.microsoft.com) → request the package
4. Approve as admin, then confirm jamie.test is now in `SG-Sales` and assigned to the app

## How I verified it
- [ ] helpdesk.test couldn't create users until the role was activated and approved
- [ ] PIM audit shows the activation, justification and approver
- [ ] Access review removed the denied user automatically
- [ ] Access package request → approval → group + app access granted, with an end date

## Screenshots
- `images/08-pim-role-settings.png`
- `images/08-pim-activation.png`
- `images/08-access-review-results.png`
- `images/08-access-package-policy.png`

## What I learned
<!-- Your words -->

## Interview talking points
- "With PIM nobody holds standing admin rights: they're eligible, activate for a couple of hours with MFA, a justification and approval, and it's all audited."
- "Access reviews stop access building up over time. Auto-apply means denied access is actually removed."
- "Access packages turn 'add me to these five things' tickets into one self-service request with approval and an expiry date."
