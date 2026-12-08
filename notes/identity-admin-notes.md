# Identity and access admin notes (Microsoft Entra ID)

**Microsoft Identity and Access Administrator (Associate).** A hands-on admin exam: it expects you to know *where* things are configured and *which licence* they need, not just the concepts. Check the current skills outline on Microsoft Learn before booking; it's updated regularly. Four areas:

1. Implement and manage user identities
2. Implement authentication and access management
3. Plan and implement workload identities (apps)
4. Plan and automate identity governance

Labs in this repo that match each area are noted as → **Lab NN**.

---

## Licence cheat sheet (asked a lot)
| Feature | Needs |
|--------|-------|
| Users, groups, basic SSO, security defaults | Free |
| Conditional Access, dynamic groups, group-based licensing, SSPR writeback to on-prem, App Proxy | **P1** |
| ID Protection (risk-based policies), PIM, access reviews (for most scenarios) | **P2** |
| Entitlement management (basic), lifecycle workflows and advanced governance | **P2 / Entra ID Governance** |

---

## 1. Implement and manage user identities

### Tenant configuration → Lab 01
- **Custom domains**: add the domain, prove ownership with a **TXT** (or MX) DNS record, then set as primary if needed
- **Company branding**: sign-in page logo, background, text
- **Tenant-wide settings**: *User settings* (can users register apps? create tenants? access the admin portal?)
- **Administrative units (AUs)**: scope an admin role to a subset of users (e.g. Helpdesk Admin for the Aberdeen office only). Needs P1 for the admins
- **Device settings**: who can join devices to Entra, require MFA to join

### Users and groups → Labs 02, 04
- Bulk create/invite/delete via **CSV upload** in the portal, or Graph PowerShell
- **Usage location** must be set before assigning licences
- **Group-based licensing** (P1): licence a group, members inherit; check for licence assignment errors (e.g. conflicting service plans, not enough licences)
- **Dynamic groups** (P1): rule syntax `user.department -eq "Sales"`, `user.jobTitle -contains "Engineer"`; members can't be added manually
- Deleted users/groups (Microsoft 365 groups) restorable for **30 days**

### External identities
- **B2B collaboration**: invite guests (`#EXT#` in their UPN); they sign in with their own identity
- **External collaboration settings**: who can invite guests, guest user access level, allow/deny list of domains
- **Cross-tenant access settings**: inbound/outbound trust with specific organisations (e.g. trust their MFA and compliant devices)
- **B2B direct connect**: used for Teams shared channels
- **Guest access reviews** to clean up old guests

### Hybrid identity
- **Microsoft Entra Connect Sync** (full server) vs **Entra Cloud Sync** (lightweight agents, multiple disconnected forests)
- Sign-in methods: **password hash sync** (recommended, also enables leaked-credential detection), **pass-through authentication** (agent checks password on-prem), **federation** (AD FS)
- **Seamless SSO**: domain-joined PCs sign in to cloud apps without re-entering password
- **Password writeback** (P1): SSPR resets written back to on-prem AD
- **Entra Connect Health**: monitors sync and AD FS
- Source of authority: synced users must be edited **on-prem**, not in Entra

---

## 2. Authentication and access management

### Authentication methods → Lab 03
- Managed in **Authentication methods → Policies**: Microsoft Authenticator, FIDO2, Windows Hello for Business, Temporary Access Pass, certificate-based auth, SMS, voice, email OTP
- **Temporary Access Pass (TAP)**: time-limited passcode for onboarding or recovering a user without MFA, so they can register passwordless methods
- **Number matching** in Authenticator push stops MFA-fatigue attacks
- **Authentication strengths**: Conditional Access can require e.g. "phishing-resistant MFA" (FIDO2 / WHfB / CBA)
- **Combined registration**: MFA and SSPR registered in one place (`mysignins.microsoft.com/security-info`)
- **Registration campaign**: nudge users to set up Authenticator

### SSPR → Lab 03
- Scope: None / Selected group / All
- Number of methods required (1 or 2), which methods
- Security questions allowed for users, **never for admins**
- Admins always get a strong two-method policy regardless of your settings

### Password protection
- **Global banned password list** (Microsoft-managed) + **custom banned list** (e.g. company name)
- **Smart lockout**: lockout threshold and duration in the cloud; tells real users apart from attackers
- Can extend to on-prem AD with the password protection agents

### Conditional Access → Lab 05
- Assignments: users/groups/roles/guests, target resources (apps, user actions like "register security info"), conditions (user risk, sign-in risk, device platform, locations, client apps, filter for devices)
- Controls: **block** or **grant** (require MFA, authentication strength, compliant device, hybrid joined device, approved app, app protection policy, terms of use, password change)
- **Session controls**: sign-in frequency, persistent browser session, app-enforced restrictions, Conditional Access App Control (Defender for Cloud Apps)
- **Named locations**: IP ranges or countries; mark as trusted
- **Report-only** to test; **What If** to simulate; sign-in logs to troubleshoot
- **Exclude break-glass accounts**
- **Multiple policies combine**: all applicable policies apply, and **block wins**
- **Continuous access evaluation (CAE)**: revokes access in near real time on events like user disabled or password changed

### Microsoft Entra ID Protection (P2)
- **User risk** (account probably compromised, e.g. leaked credentials) → policy: require **secure password change**
- **Sign-in risk** (this sign-in is suspicious, e.g. anonymous IP, impossible travel, unfamiliar properties) → policy: require **MFA**
- Configure risk-based policies **in Conditional Access** (recommended)
- Reports: risky users, risky sign-ins, risk detections; admins can **confirm compromised** or **dismiss risk**

### Global Secure Access
- **Microsoft Entra Internet Access** and **Private Access**: Microsoft's identity-centric secure web gateway and VPN replacement (zero trust network access). Know what they are at a high level.

---

## 3. Workload identities and app access → Lab 07

### Key terms
- **App registration**: the app's global definition (application object), where developers configure redirect URIs, secrets/certificates and API permissions
- **Enterprise application**: the **service principal**, the app's instance in *your* tenant; where admins assign users, configure SSO and see sign-ins
- **Managed identity**: identity for Azure resources with credentials Azure rotates. **System-assigned** (tied to one resource, deleted with it) vs **user-assigned** (standalone, reusable)

### SSO options for enterprise apps
- **SAML**: set Identifier (Entity ID), Reply URL (ACS), download the federation metadata/certificate for the app
- **OpenID Connect / OAuth**: modern apps, usually from the gallery or app registration
- **Password-based**: Entra stores credentials and fills them in (My Apps extension)
- **Linked**: just a tile pointing at the app

### Permissions and consent
- **Delegated permissions**: app acts *as the signed-in user*
- **Application permissions**: app acts *as itself* (daemon/background); always needs admin consent
- **User consent settings**: allow, allow for verified publishers with low-risk permissions only, or don't allow
- **Admin consent workflow**: users request, admins approve
- **Illicit consent grant** attack: a malicious app tricks users into consenting; restrict user consent to prevent

### Other app topics
- **Assignment required?** = Yes means only assigned users/groups can sign in
- **Provisioning (SCIM)**: automatically create/update/disable users in SaaS apps (e.g. ServiceNow, Salesforce)
- **Application Proxy** (P1): publish on-prem web apps securely without opening inbound firewall ports
- **My Apps portal** (`myapps.microsoft.com`): user's app launcher
- **Microsoft Defender for Cloud Apps**: discover shadow IT, app governance, session control via Conditional Access App Control
- Monitor app credentials: **expiring secrets and certificates** break SSO, a common ticket

---

## 4. Identity governance → Lab 08

### Entitlement management
- **Catalog**: a container of resources (groups, apps, SharePoint sites) with catalog owners
- **Access package**: a bundle of resources users can **request**, with **policies**: who can request (internal/external), approval stages, **expiry**, access reviews
- Great for **external** partners: their account is created on approval and removed when access expires
- **Connected organisations**: external organisations allowed to request

### Access reviews
- Review members of **groups**, **app assignments**, **access packages**, or **privileged roles**
- Reviewers: group owners, managers, selected users, or **self-review**
- Recurrence (weekly to annually), duration
- **Auto-apply results** and "if reviewers don't respond": remove access / approve / take recommendations
- Recommendations based on **last sign-in** (inactive 30 days)

### Privileged Identity Management (PIM) (P2)
- **Eligible** vs **active** assignments: eligible users must **activate** the role when needed
- Activation settings: maximum duration, require **MFA**, **justification**, **ticket number**, **approval**
- **Time-bound** assignments (start/end dates)
- Covers **Entra roles**, **Azure resource roles** and **PIM for Groups**
- Alerts (e.g. too many Global Admins, roles assigned outside PIM) and audit history
- Use access reviews on privileged roles

### Lifecycle workflows (Entra ID Governance)
- Automate **joiner** (send TAP to manager, add to groups), **mover**, **leaver** tasks (remove groups, disable, delete) based on attributes like `employeeHireDate` / `employeeLeaveDateTime`

### Terms of use
- Users must accept a PDF before accessing apps; enforced through Conditional Access

### Monitoring
- **Sign-in logs**: interactive, non-interactive, service principal, managed identity sign-ins
- **Audit logs**: who changed what
- **Provisioning logs**
- Retention in Entra is limited (7 days Free, 30 days P1/P2), so use **diagnostic settings** to send logs to a **Log Analytics workspace**, storage account or event hub (e.g. for **Microsoft Sentinel**)
- **Workbooks** for reporting; **KQL** to query logs in Log Analytics
- **Identity Secure Score**: recommendations to improve identity posture

---

## Quick memory hooks
- **App registration = definition; enterprise app = service principal in your tenant.**
- **Delegated = as the user; application = as the app (admin consent).**
- **Eligible (PIM) = must activate. Active = always on.**
- **User risk → password change. Sign-in risk → MFA.**
- **Block wins** in Conditional Access.
- **P2 = PIM, ID Protection, access reviews.**
- **Synced users are edited on-prem.**
- **Security questions: never for admins.**

## Free study resources
- Microsoft Learn: SC-300 learning path and the free **Practice Assessment**
- Microsoft Learn **Exam Readiness Zone** videos
- John Savill's Technical Training (YouTube): SC-300 study cram
