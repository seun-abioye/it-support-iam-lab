# Lab 07: Enterprise app SSO, assignment and consent

## Goal
Add a SaaS app to the tenant, configure single sign-on, control who can use it, and lock down user consent.

## Why it matters
"I can't get into [app]" tickets are often app assignment or SSO problems, not passwords. In identity roles, onboarding apps to SSO is core work. (SC-300 area 3: workload identities.)

## What you need
- Lab tenant with test users and groups from labs 01–04
- Entra ID Free is enough for basic SSO; P1 if you want group-based assignment

## Part A: Add a gallery app with SAML SSO
1. *Enterprise applications → New application → Microsoft Entra SAML Toolkit* (a free test app in the gallery made for practising SAML)
2. *Single sign-on → SAML*. Fill in Basic SAML Configuration from the toolkit's instructions (Identifier / Entity ID, Reply URL)
3. Note the **Attributes & Claims** (what Entra sends to the app, e.g. `user.userprincipalname`) and the **SAML signing certificate** and its **expiry date**
4. Test with *Test this application*

## Part B: Control access
1. *Properties → Assignment required? → **Yes***
2. *Users and groups → Add assignment →* `SG-Sales` (or a user if on Free)
3. Sign in at [myapps.microsoft.com](https://myapps.microsoft.com) as a user **in** the group: the tile appears and opens the app
4. Sign in as a user **not** assigned: access is denied (note the error code from the sign-in log, e.g. AADSTS50105)

## Part C: App registration vs enterprise app
1. *App registrations → New registration →* `Lab-API-Demo` (single tenant)
2. Open *Enterprise applications* and find `Lab-API-Demo` there too: that's its **service principal**
3. On the app registration, look at *Certificates & secrets* and *API permissions*. Add Microsoft Graph `User.Read` (**delegated**) and `User.Read.All` (**application**) and see that the application permission needs **admin consent**
4. Don't create a secret unless you need one; if you do, set the shortest expiry and delete it after the lab

## Part D: Lock down user consent
1. *Enterprise applications → Consent and permissions → User consent settings →* **Allow user consent for apps from verified publishers, for selected permissions** (or *Do not allow*)
2. *Admin consent settings →* turn on the **admin consent request workflow**, with yourself as reviewer
3. Explain in "What I learned" why this protects against **illicit consent grant** attacks

## How I verified it
- [ ] Assigned user could open the app from My Apps
- [ ] Unassigned user was blocked; sign-in log shows the error code
- [ ] I can explain the difference between the app registration and the enterprise app
- [ ] User consent restricted and admin consent workflow on

## Screenshots
- `images/07-saml-config.png`
- `images/07-assignment-required.png`
- `images/07-signin-log-not-assigned.png`

## What I learned
<!-- Your words -->

## Interview talking points
- "If a user can't access an app, I check whether assignment is required and whether they're in the assigned group, and read the error code in the sign-in log."
- "An expired SAML signing certificate breaks SSO for everyone, so I'd track expiry dates."
- "App registration is the definition; the enterprise app is the service principal in our tenant, where assignment and SSO are managed."
