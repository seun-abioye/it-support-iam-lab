# Lab 06 (optional): On-prem Active Directory with PowerShell

## Goal
Build a small Windows Server domain and practise the classic service desk AD tasks: unlocks, resets, group changes, through both the GUI and PowerShell.

## Why it matters on a service desk
Many organisations still run on-prem Active Directory, often synced to Entra ID (hybrid). "My account is locked" is one of the most common tickets in any service desk.

## What you need
- Windows 11 Pro with **Hyper-V** enabled (*Turn Windows features on or off → Hyper-V*)
- **Windows Server evaluation** ISO (free 180-day trial from the Microsoft Evaluation Center)
- 4 GB RAM and around 40 GB disk for the VM

## Part A: Build the domain controller
1. Create a Hyper-V VM, install Windows Server (Desktop Experience)
2. Give it a static IP and rename it `DC01`
3. *Server Manager → Add roles and features →* **Active Directory Domain Services**
4. *Promote this server to a domain controller →* new forest `lab.local`
5. After reboot, open **Active Directory Users and Computers** (ADUC)

## Part B: Structure
1. Create OUs: `Lab Users`, `Lab Groups`
2. Create users `alex.test`, `jamie.test` in `Lab Users`
3. Create security group `GG-Finance` in `Lab Groups`

## Part C: Account lockout
1. *Group Policy Management → Default Domain Policy → Computer Configuration → Policies → Windows Settings → Security Settings → Account Policies → Account Lockout Policy*: set threshold to **5** invalid attempts
2. Lock alex.test out (wrong password 5 times from a client VM, or use `runas /user:LAB\alex.test cmd` with bad passwords)
3. Find and fix it with PowerShell on DC01:

```powershell
# Who is locked out?
Search-ADAccount -LockedOut | Select-Object Name, SamAccountName

# Details for one user
Get-ADUser alex.test -Properties LockedOut, BadLogonCount, LastBadPasswordAttempt, PasswordLastSet

# Unlock
Unlock-ADAccount -Identity alex.test

# Reset password and force change at next logon
Set-ADAccountPassword -Identity alex.test -Reset -NewPassword (Read-Host "New password" -AsSecureString)
Set-ADUser -Identity alex.test -ChangePasswordAtLogon $true
```

4. Do the same in ADUC: right-click user → **Reset Password** → tick *Unlock the user's account*

## Part D: Groups and disabling
```powershell
Add-ADGroupMember -Identity GG-Finance -Members jamie.test
Get-ADPrincipalGroupMembership jamie.test | Select-Object Name
Remove-ADGroupMember -Identity GG-Finance -Members jamie.test -Confirm:$false
Disable-ADAccount -Identity jamie.test     # leaver
```

## Part E: Find out *why* the lockout keeps happening
Repeated lockouts often come from an old password saved somewhere (phone mail app, mapped drive, saved credential).
- On the DC, open **Event Viewer → Windows Logs → Security** and filter for **Event ID 4740** (account locked out). The *Caller Computer Name* shows which machine sent the bad passwords.
- On the user's PC: *Credential Manager* → remove old saved credentials.

## How I verified it
- [ ] Locked out alex.test and saw `LockedOut : True`
- [ ] Unlocked with PowerShell and alex.test could log in
- [ ] Found event 4740 showing the source computer

## Screenshots
- `images/06-aduc.png`
- `images/06-locked-out-powershell.png`
- `images/06-event-4740.png`

## What I learned
<!-- Your words -->

## Interview talking points
- "For a locked account I unlock it, but if it keeps happening I check event 4740 for the source. It's usually a saved old password on a phone or mapped drive."
- "I used AD daily at Computershare for resets, unlocks and access. This lab is where I practised the PowerShell side."
