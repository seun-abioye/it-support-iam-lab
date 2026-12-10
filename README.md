# IT Support & Identity Lab — Seun Abioye

Hands-on labs and notes covering the day-to-day work of an IT service desk and the identity and access basics behind it. Built in my own test environment after finishing an MSc in Project Management at Robert Gordon University.

**Background:** Service Desk Analyst at Computershare (ServiceNow, Active Directory, MFA resets, joiners/movers/leavers, Citrix, VPN, Microsoft 365), Online Fraud Operations at Lloyds Banking Group, and an MSc in IT with Cyber Security.

**Long-term goal:** Identity and Access Management and Cloud Security.

[LinkedIn](https://www.linkedin.com/in/oluwaseun-abioye/)

---

## Labs

All labs run in my own Microsoft Entra ID test tenant (no real users or company data). Each lab includes the goal, the steps, how I verified the result, and screenshots.

| # | Lab | Skills shown | Status |
|---|-----|--------------|--------|
| 01 | [Build a test tenant and prove least privilege](labs/01-tenant-setup.md) | Entra admin center, admin roles (RBAC), break-glass account, security defaults, PowerShell role audit | ✅ Done |
| 02 | [Joiner / mover / leaver](labs/02-joiner-mover-leaver.md) | User lifecycle, security groups, permission creep, secure offboarding, sign-in logs, PowerShell automation | ✅ Done |
| 03 | [Password and MFA resets, self-service password reset](labs/03-password-mfa-reset.md) | Identity verification, group-based licensing, SSPR pilot, audit logs | ✅ Done |
| 04 | [Dynamic groups and the Helpdesk Administrator role](labs/04-groups-access.md) | Dynamic groups (automatic movers), least-privilege service desk role, RBAC testing | ✅ Done |
| 05 | [Conditional Access: require MFA](labs/05-conditional-access.md) | Report-only mode, What If testing, break-glass exclusion | ✅ Done |
| 06 | [On-prem Active Directory with PowerShell](labs/06-onprem-ad-powershell.md) *(optional)* | Lockouts, unlocks, resets, groups in AD DS | ⬜ To do |
| 07 | [Enterprise app SSO, assignment and consent](labs/07-enterprise-app-sso.md) | SAML SSO, app assignment, app registrations, consent settings | ⬜ To do |
| 08 | [Identity governance](labs/08-identity-governance.md) | PIM, access reviews, entitlement management access packages | 🟡 Part A (PIM) done |

## Notes

- [Service desk fundamentals: ITIL, priorities and SLAs](notes/service-desk-fundamentals.md)
- [Troubleshooting playbooks: login, lockout, Outlook, VPN, Citrix](notes/troubleshooting-playbooks.md)
- [Example knowledge-base article](notes/kb-article-example.md)
- [Identity and access admin notes (Entra ID)](notes/identity-admin-notes.md)

## Scripts

- [`scripts/new-starter.ps1`](scripts/new-starter.ps1): creates a new starter and adds them to a security group (Microsoft Graph via Azure Cloud Shell)
- [`scripts/leaver.ps1`](scripts/leaver.ps1): offboards a leaver: blocks sign-in, revokes sessions, removes assigned group memberships

---

*Everything here was done in a personal test environment. No employer systems, data or screenshots are included.*
