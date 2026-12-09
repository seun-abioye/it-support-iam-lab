# Lab 04: Dynamic groups and the Helpdesk Administrator role

## Goal
Make access follow HR data automatically with a **dynamic group**, and prove that the narrowest service desk role, **Helpdesk Administrator**, can do helpdesk work and nothing more.

## Why it matters
Most access requests are solved by putting someone in the right group. If that's done by hand, every move between departments needs a ticket, and old access tends to stay behind (permission creep). And if service desk staff have more admin rights than they need, a stolen service desk account becomes a stolen admin account. This lab tackles both. Security vs Microsoft 365 groups and assigned groups were already covered in [Lab 02](02-joiner-mover-leaver.md), so this lab focuses on the new skills.

---

## Part A: A dynamic group

### Step 1: Create the group
*Groups → New group*: Security, name **`DYN-Sales`**, membership type **Dynamic user**, rule:

```
user.department -eq "Sales"
```

**Why:** the group's members are decided by a rule on a user attribute, not by an admin. When HR changes someone's department, their access follows on its own. Dynamic groups need Entra ID P1/P2.

![The DYN-Sales rule: user.department -eq "Sales"](images/04-dyn-rule.png)

### Step 2: Watch it fill itself
Within a few minutes the group had **4 members**: Jamie Clarke, Riley Hughes, Sam Patel and Taylor Joiner. Riley and Taylor already had *Department = Sales* from Lab 02. **Nobody was added by hand**: the rule found everyone who matched.

![DYN-Sales members: four users added automatically](images/04-dyn-members.png)

### Step 3: The mover test
Changed **Jamie Clarke's department to Finance**. A few minutes later Jamie had **dropped out of DYN-Sales automatically**.

**Why this is the key result:** in Lab 02, when Taylor changed department, I had to remember to remove the old groups by hand. Here HR changes one field and the old access goes. This is how organisations stop permission creep at scale.

![DYN-Sales after the mover test: Jamie removed automatically](images/04-dyn-mover-removed.png)

---

## Part B: The Helpdesk Administrator role

**Why:** in [Lab 01](01-tenant-setup.md) I proved User Administrator is weaker than Global Admin. But a first-line service desk analyst doesn't create or delete accounts, so they don't need User Administrator either. **Helpdesk Administrator** is narrower: it resets passwords for **non-admin users only**. That's least privilege applied to the service desk itself.

### Setup
- Created **Priya Shah** (job title *Service Desk Analyst*)
- *Users → Priya Shah → Assigned roles → + Add assignments → Helpdesk Administrator*

Because the P2 trial switches on **Privileged Identity Management (PIM)**, the portal asks whether the role should be **Active** (always on) or **Eligible** (switched on only when needed). I chose Active here; Eligible is the subject of Lab 08.

### Tests (signed in as Priya in an InPrivate window)

| Action as Helpdesk Administrator | Expected | Result |
|---|---|---|
| Reset a standard user's password (Alex Morgan) | Allowed | ✅ **"Password has been reset"** |
| Reset an admin's password (Lab Admin, a User Administrator) | Blocked | ❌ **"The password can not be reset… incorrect level of administrative privilege"** |
| Create a new user | Blocked | ❌ **"Create new user" greyed out** |

![Helpdesk Administrator resetting a standard user's password](images/04-helpdesk-reset-allowed.png)

![Helpdesk Administrator blocked from resetting another admin](images/04-helpdesk-blocked-admin-reset.png)

![Helpdesk Administrator: Create new user greyed out](images/04-helpdesk-cannot-create-user.png)

**Why the admin block matters:** if an attacker phished a service desk account, they still couldn't reset an admin's password and take over a more powerful account. Each step down in role reduces what a compromised account can do.

---

## How I verified it
- [x] Dynamic group picked up every user matching the rule, with no manual adds
- [x] Changing a user's department removed them from the group automatically
- [x] Helpdesk Administrator could reset a standard user
- [x] Helpdesk Administrator was blocked from resetting an admin and from creating users

## What I learned
- Dynamic groups make access follow HR data, so movers lose old access without a ticket.
- Helpdesk Administrator is the right role for first-line work: resets for standard users only.
- Each narrower role shrinks what a compromised account can do.

## Interview talking points
- "I built a dynamic group on the department attribute. When I changed a user's department, they left the group automatically, with no mover ticket and no permission creep."
- "For service desk staff I'd use Helpdesk Administrator, not User Administrator. I tested it: it reset a standard user, but was blocked from resetting an admin and from creating accounts."
- "Least privilege isn't one rule. It's choosing the narrowest role at every level: Global Admin, User Administrator, Helpdesk Administrator."
