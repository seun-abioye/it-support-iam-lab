# KB0001 – How to set up Microsoft Authenticator on a new phone

**Audience:** All staff
**Applies to:** Microsoft 365 / Microsoft Entra ID accounts
**Last reviewed:** <!-- date -->

## Summary
If you've got a new phone, you need to move Microsoft Authenticator to it before you can approve sign-ins. Follow the steps that match your situation.

## Before you start
- You'll need your computer and your new phone
- If you **still have your old phone**, follow Option A
- If you **no longer have your old phone**, follow Option B

## Option A: You still have your old phone
1. On your computer, go to **https://mysignins.microsoft.com/security-info** and sign in (approve on your old phone)
2. Select **Add sign-in method → Authenticator app**
3. Install **Microsoft Authenticator** on your new phone from the App Store or Google Play
4. In the app: **+ → Work or school account → Scan QR code**, and scan the code on your computer
5. Approve the test notification
6. Back on the Security info page, **delete** the old phone entry

## Option B: You no longer have your old phone
1. Contact the IT Service Desk on <!-- number / portal -->
2. We'll verify your identity (you'll be asked questions; we may call you back on the number we hold)
3. We'll reset your MFA. At your next sign-in you'll be asked to set it up again
4. Follow steps 3–5 of Option A when prompted

> IT will **never** ask you to read out a code or approve a sign-in you didn't start. If you get an unexpected MFA prompt, press **Deny** and report it to IT.

## Still having trouble?
Raise a ticket and include: your username, the error message (a screenshot helps) and the time it happened.

---
*Service desk notes (internal): Entra admin center → Users → [user] → Authentication methods → Require re-register MFA. Log the verification method used in the ticket.*
