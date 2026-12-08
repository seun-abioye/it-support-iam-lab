# Lab 04: Groups and least-privilege access

## Goal
Understand group types and admin roles, and prove that a helpdesk role can do helpdesk work and nothing more.

## Why it matters on a service desk
Most access requests ("I need access to the Finance share", "add me to this Teams site") are solved by adding someone to the right group. Knowing which group type does what, and what your own admin role allows, keeps you from giving too much access.

## Key ideas
| Group type | Used for |
|-----------|----------|
| **Security group** | Granting access to apps, files and resources; assigning licences |
| **Microsoft 365 group** | Collaboration: shared mailbox, calendar, Teams, SharePoint site |

| Membership type | How members get in |
|----------------|--------------------|
| **Assigned** | An admin or owner adds them manually |
| **Dynamic user** | A rule adds them automatically, e.g. `user.department -eq "Sales"` *(needs P1)* |

## Steps

### Part A: Group types
1. Create `SG-HR-Files` (Security, Assigned) and add sam.test
2. Create `M365-Project-Alpha` (Microsoft 365, Assigned). Notice it gets an email address
3. *(P1/trial)* Create `DYN-Sales` (Security, **Dynamic user**) with rule `user.department -eq "Sales"`. Set a test user's department to Sales and watch them join (can take a few minutes)

### Part B: Least-privilege admin role
1. Create `helpdesk.test` user
2. *Roles & admins → **Helpdesk Administrator** → Add assignments → helpdesk.test*
3. Sign in as helpdesk.test and try:
   - Reset a normal user's password: **should work**
   - Reset a Global Administrator's password: **should fail**
   - Create a new user: **should fail** (needs User Administrator)
4. Record the results in the table below

| Action as Helpdesk Administrator | Expected | Result |
|---------------------------------|----------|--------|
| Reset non-admin password | Allowed | |
| Reset Global Admin password | Blocked | |
| Create user | Blocked | |

### Part C: Group owners
1. Make sam.test an **owner** of `SG-HR-Files`
2. Sign in as sam.test at [myaccount.microsoft.com](https://myaccount.microsoft.com) → Groups, and add a member
3. Point: owners can manage their own group, so not every access request needs the service desk

## How I verified it
- [ ] Results table filled in from real tests
- [ ] Dynamic group picked up the user automatically (if P1)
- [ ] Audit log shows helpdesk.test's successful and blocked actions

## Screenshots
- `images/04-group-types.png`
- `images/04-helpdesk-role-blocked.png`

## What I learned
<!-- Your words -->

## Interview talking points
- "Least privilege: the service desk gets Helpdesk Administrator, not Global Admin. I tested what that role can and can't do."
- "Security groups grant access; Microsoft 365 groups are for collaboration. Dynamic groups reduce manual mover work."
- "This is the RBAC side of identity and access management, the area I want to grow into."
