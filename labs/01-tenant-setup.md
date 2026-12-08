# Lab 01: Build a test tenant and prove least privilege

**Status:** ✅ Done (4 December 2026)
**Skills shown:** Microsoft Entra ID user administration · role-based access control (RBAC) · least privilege · emergency access accounts · security defaults / MFA · access testing · Microsoft Graph and Azure PowerShell

> **In one sentence:** I built a small Microsoft Entra ID organisation, gave my daily admin account only the access it needs, and proved with four tests and a PowerShell audit that it can do its job and nothing more.

---

## Why this lab matters
Every service desk task after this one (password resets, new starters, access changes) happens in Microsoft Entra ID, Microsoft's cloud identity system (formerly Azure AD). Before touching users, it helps to understand **who is allowed to do what, and why**:

- If every admin used the most powerful role, one phished account or one wrong click could damage the whole organisation.
- So organisations follow **least privilege**: each person gets only the role their job needs.
- They also keep **emergency access** ready in case normal sign-in ever breaks.

This lab sets up exactly that, then tests it.

## Environment
- Azure free account with **Microsoft Entra ID Free**: a personal test tenant with no real users or company data.
- **Security defaults: Enabled.** MFA is required and legacy authentication is blocked.

---

## Step 1: Create the tenant

**What I did:** I signed up for an Azure free account with a personal email. This created a tenant (my own Entra ID directory) with a permanent default domain, `<tenant>.onmicrosoft.com`.

**Why:** a tenant is an organisation's identity boundary. All users, groups, roles and policies live inside it. Using a separate test tenant means I can practise freely without any risk to a real organisation. You should never practise on an employer's systems.

**Good to know:** every tenant keeps its `onmicrosoft.com` domain for ever. Real organisations add and verify their own domain (such as `company.com`) through DNS, so users sign in with their work email address.

---

## Step 2: Create an emergency access ("break-glass") account

**What I did:** I created **Break Glass 01**, assigned it **Global Administrator**, and recorded its password offline on paper.

**Why:** sign-in protections such as MFA, Conditional Access policies and links to on-premises systems can fail or be misconfigured, and that can lock **every** admin out at once. For example:
- an admin creates a policy that blocks all users, including themselves
- the MFA service has an outage
- the only Global Admin leaves the company, or loses their phone

Without a way back in, the organisation would have to wait on Microsoft support while nobody can fix anything. A break-glass account is the spare key kept in a safe:

| Design choice | Reason |
|---|---|
| Cloud-only (`onmicrosoft.com`) | Still works if on-premises servers or sync are down |
| Global Administrator | Can undo whatever caused the lockout |
| Excluded from Conditional Access *(set up in Lab 05)* | A bad policy can't lock it out |
| Password stored offline | Can't be phished or stolen from a password manager |
| Never used day to day, sign-ins monitored | Any sign-in is either a real emergency or an attack |

Microsoft recommends **two** emergency accounts. One is enough for a lab.

---

## Step 3: Create a separate daily admin with least privilege

**What I did:** I created **Lab Admin** (`lab.admin`) and gave it **User Administrator only**.

![Lab Admin holds only User Administrator](images/01-admin-roles.png)

**Why:** there are two rules here.
1. **Least privilege.** Daily user work (creating users, editing details, resetting standard users' passwords, managing groups) needs **User Administrator**, not Global Administrator. If this account were compromised, the damage would be limited.
2. **Separate admin accounts.** Admin work happens on a dedicated `admin` account, not on the account used for email and browsing. That's where phishing usually lands, so a compromised everyday account doesn't hand over admin rights.

**Reading the screenshot:** *Assignment path: Direct* means the role was given to this user personally. Larger organisations often assign roles **through groups**, or **only when needed** through Privileged Identity Management (PIM, covered in Lab 08).

---

## Step 4: Check security defaults

**What I did:** I opened *Overview → Properties → Manage security defaults* and confirmed it was **Enabled**, then left it on.

**Why:** most account takeovers come from stolen or guessed passwords. Microsoft reports that MFA blocks **99.9%** of those attacks, and that tenants with security defaults turned on see about **80% fewer** compromises. Security defaults are Microsoft's free baseline:
- everyone must register for MFA
- admins always do MFA
- legacy sign-in methods that can't do MFA (such as old POP/IMAP mail clients) are blocked

Larger organisations switch security defaults **off** and use **Conditional Access** instead, which allows targeted rules such as "require MFA only off the corporate network". The two can't run together; Lab 05 makes that switch.

**Service desk link:** this setting explains calls like *"why is it asking me to set up the Authenticator app?"* and *"my old mail app stopped working"*.

---

## Step 5: Create test users with department and job title

**What I did:** I created three ordinary staff accounts with no admin roles, then renamed them to realistic names and fixed a display-name typo.

| User | Department | Job title |
|---|---|---|
| Alex Morgan | Finance | Finance Assistant |
| Jamie Clarke | Sales | Sales Executive |
| Sam Patel | IT | Service Desk Analyst |

![All users](images/01-users-list.png)

**Why:**
- **Safe practice targets.** Labs 02–04 need normal users for joiner/mover/leaver work, resets and group access. You never practise on a real person's account, or on your own admin accounts.
- **Department and job title drive access.** Dynamic groups (*"everyone with Department = Finance joins the Finance group"*), the address book and HR-driven joiner/mover/leaver processes all rely on these fields being correct.
- **Renaming is a real task.** Updating a display name, first and last name, and UPN is what happens when someone changes their name or HR corrects a typo.

**Two rules I met along the way:**
- **The UPN (sign-in name) follows email rules.** Only letters, numbers and `' . - _ ! # ^ ~` are allowed, and a full stop can't start or end the name. That's why the portal flagged `alex.` before I had finished typing.
- **Every UPN needs a domain** picked from the dropdown.

---

## Step 6: Prove least privilege works (tests A–D)

**Why test at all?** Assigning a role is only half the job. Admins and auditors need **evidence** that permissions behave as intended. I signed in as **Lab Admin** in a private browser window and tried four actions: one that should work and three that shouldn't.

Signing in also showed security defaults at work: I had to **change the temporary password** and **register MFA** before I could use the account.

| Test | Action as Lab Admin (User Administrator) | Expected | Result |
|---|---|---|---|
| A | Reset a standard user's password | Allowed | ✅ Allowed |
| B | Reset a Global Admin's password | Blocked | ✅ Blocked |
| C | Add or remove Global Administrator assignments | Blocked | ✅ Greyed out |
| D | Turn off security defaults | Blocked | ✅ "Insufficient privileges" |

### Test A: reset a standard user (allowed)
![Test A: reset allowed for a standard user](images/01-reset-allowed.png)

Resetting ordinary users' passwords is the core of a User Administrator's job. The user gets a **temporary password that must be changed at next sign-in**, so the admin never knows the user's real password.

### Test B: reset a Global Admin (blocked)
![Test B: reset blocked for a Global Admin](images/01-blocked-reset.png)

This is **privilege escalation protection**. If a lower admin could reset a higher admin's password, they could sign in as that admin and take over the tenant. Entra blocks it: *"incorrect level of administrative privilege"*.

### Test C: assign the Global Administrator role (blocked)
![Test C: cannot assign Global Administrator](images/01-assign-blocked.png)

Lab Admin can **see** who holds Global Administrator but can't **change** it. Only a Privileged Role Administrator or Global Administrator can hand out admin roles; otherwise a User Administrator could simply promote itself. The page also shows a useful audit fact: the tenant has exactly **two** Global Admins. Microsoft recommends **fewer than five**.

### Test D: turn off security defaults (blocked)
![Test D: cannot change security defaults](images/01-security-defaults-blocked.png)

Lab Admin could **open** the setting, and the dropdown looked usable. The block only appeared on **Save**: *"Insufficient privileges to complete the operation"*, and security defaults stayed **Enabled**. **Lesson:** you prove least privilege by *attempting* the change, not by looking at the page. The **notifications bell** and **audit log** are where you confirm what really happened.

---

## Step 7: The same checks in PowerShell

**Why PowerShell?** Clicking through the portal is fine for one user. Real IAM and service desk teams script their work for:
- **bulk changes:** fifty new starters from an HR spreadsheet
- **audits:** *"who holds an admin role?"* answered with one command
- **repeatability:** the same steps every time, with no missed clicks

I used **Azure Cloud Shell**, a PowerShell window inside the Azure portal with nothing to install.

### List users and fix data-quality errors
```powershell
Get-AzADUser -Select Department,JobTitle -AppendSelected |
    Select-Object DisplayName,Department,JobTitle | Format-Table
```
The list showed two job-title typos ("Finance Assistance", "IT Administartor") that are easy to miss when looking at profiles one by one. I fixed them and re-ran the list to check:
```powershell
Get-AzADUser -DisplayName "Alex Morgan" | Update-AzADUser -JobTitle "Finance Assistant"
Get-AzADUser -DisplayName "Lab Admin"   | Update-AzADUser -JobTitle "IT Administrator"
```
![Job titles corrected with PowerShell](images/01-ps-fix-jobtitles.png)

**Why it matters:** find, fix, verify. Confirming a change worked before closing the ticket is how changes should be done.

### Audit admin role membership through Microsoft Graph
```powershell
(Invoke-AzRestMethod -Method GET -Uri 'https://graph.microsoft.com/v1.0/directoryRoles?$expand=members').Content |
    ConvertFrom-Json | ForEach-Object value |
    ForEach-Object { "`n== $($_.displayName) =="; $_.members.displayName }
```
![Admin role audit](images/01-ps-role-audit.png)

**Result:** Global Administrator = Tenant Owner and Break Glass 01; User Administrator = Lab Admin. That matches the design exactly. *"Who holds privileged roles?"* is the first question of any **access review**.

### Troubleshooting: what went wrong, and how I solved it
1. `Connect-MgGraph` failed with *"localhost refused to connect"*. Browser sign-in sends its result back to `localhost`, but Cloud Shell runs on a Microsoft server, not my PC, so nothing was listening.
2. `Connect-MgGraph -UseDeviceCode` printed a code, but it **timed out after 120 seconds** before sign-in finished. Short-lived codes are deliberate: they limit **device-code phishing**.
3. **The fix:** I switched to the Az module, which **reuses the sign-in Cloud Shell already has**, and called the Microsoft Graph API directly with `Invoke-AzRestMethod`.

---

## What I learned
- Least privilege is provable: User Administrator could reset a standard user but was blocked from touching a Global Admin.
- Keep a break-glass account so a bad policy can never lock everyone out.
- PowerShell turns a slow portal check (who has which role) into a repeatable audit.

## Interview talking points
- "Admins should have separate accounts with the least privilege they need. My daily admin had User Administrator only, and I proved it could reset a standard user but not a Global Admin."
- "A break-glass account is a cloud-only Global Admin kept for emergencies, excluded from Conditional Access, with its password stored offline and its sign-ins monitored."
- "Security defaults are Microsoft's free baseline: MFA for everyone and no legacy authentication. Larger organisations replace them with Conditional Access."
- "Some settings can be viewed by a lower role but only changed by a higher one, so you test least privilege by attempting the change, not just by looking."
- "I used PowerShell to audit user data and admin role membership, found and fixed data-quality errors, and checked the result."
