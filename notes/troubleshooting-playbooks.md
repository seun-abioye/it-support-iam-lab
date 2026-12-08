# Troubleshooting playbooks

General method for every ticket:
1. **Identify**: what exactly is happening? Since when? Who else is affected? What changed?
2. **Reproduce / gather evidence**: error message (exact text or screenshot), time, device
3. **Start simple**: physical/network → account → application
4. **One change at a time**, testing after each
5. **Confirm with the user**, document, close (or escalate with full notes)

---

## 1. "I can't log in"
| Check | How |
|------|-----|
| Correct username? | UPN vs old username, typos, caps lock |
| Account locked? | AD: `Get-ADUser user -Properties LockedOut` / ADUC. Entra: sign-in logs |
| Account disabled? | AD `Enabled` / Entra *Account enabled* |
| Password expired? | `Get-ADUser user -Properties PasswordExpired, PasswordLastSet` |
| MFA problem? | New phone? Authenticator not prompting? → see MFA reset |
| Conditional Access block? | Entra sign-in log → *Conditional Access* tab shows which policy |
| Device issue? | Trust relationship error = device lost its domain trust → escalate / rejoin |

## 2. Repeated account lockouts
- Unlock, then **find the source**: Event ID **4740** on the domain controller shows the caller computer
- Common causes: old password saved on phone email, mapped drives with stored credentials, Credential Manager entries, a scheduled task running as the user
- Fix: remove stored credentials on each device, then unlock

## 3. Outlook not working
| Symptom | Try |
|--------|-----|
| Won't open / crashes | `outlook.exe /safe` (disables add-ins); if it works, disable add-ins one by one |
| Not syncing / old emails | Check status bar ("Disconnected", "Working offline"), check internet, check Outlook on the web. If web works, issue is local |
| Corrupt profile | Control Panel → Mail → Show Profiles → create new profile |
| Large or corrupt OST | Close Outlook, rename the `.ost` file so it rebuilds from the server |
| Keeps asking for password | Clear Credential Manager entries for Office / Outlook; check MFA |
| Mailbox full | Check quota in Outlook on the web; archive or empty Deleted Items |

**OST** = offline cache of a server mailbox (safe to rebuild). **PST** = local archive file (NOT on the server, so back it up before touching).

## 4. VPN won't connect
1. Is the internet working without VPN? (Hotel/home Wi-Fi captive portal?)
2. Exact error: authentication vs timeout vs certificate
3. Authentication error → account locked / password changed / MFA
4. Timeout → network blocking the VPN port, try another network or hotspot
5. Client version current? Restart client / reinstall
6. Many users at once → escalate as a possible major incident (VPN gateway issue)

## 5. Citrix / virtual desktop problems
| Symptom | Try |
|--------|-----|
| Can't launch desktop | Check Citrix Workspace app is up to date; sign out of Workspace and back in |
| Black screen on launch | Wait, then disconnect and reconnect; log off the session from the Workspace web portal |
| Session frozen | Disconnect from the user side, log off the stuck session (or ask 2nd line to reset it) |
| Slow | Check user's internet speed; is it one user (local) or many (server side → escalate) |
| Reset Workspace app | Workspace app → Advanced Preferences → Reset Workspace |

## 6. Slow PC
- Task Manager → CPU / memory / disk: what's using it?
- Restart (check uptime in Task Manager → Performance)
- Disk space (`C:` nearly full?)
- Pending Windows updates
- Startup apps (Task Manager → Startup)

## 7. Printer not printing
- Is it one user or everyone? (Everyone = printer or print server)
- Printer on, paper, no errors on its panel?
- Clear the queue; restart the **Print Spooler** service (`services.msc`)
- Re-add the printer / update driver

## 8. No network / no internet
```cmd
ipconfig /all          :: Do I have an IP? 169.254.x.x = no DHCP response
ping 127.0.0.1         :: Network stack OK
ping <default gateway> :: Can I reach the router?
ping 8.8.8.8           :: Can I reach the internet by IP?
nslookup google.com    :: Is DNS working?
ipconfig /release && ipconfig /renew
ipconfig /flushdns
```
If IP pings work but names don't → **DNS** problem.

## Handy Windows commands
| Command | Use |
|--------|-----|
| `whoami` / `whoami /groups` | Who am I logged in as, what groups am I in |
| `gpupdate /force` | Re-apply Group Policy |
| `gpresult /r` | Which policies applied |
| `hostname` | Computer name |
| `systeminfo` | OS version, uptime, domain |
| `tracert <host>` | Where traffic stops |
| `sfc /scannow` | Repair Windows system files |
| `eventvwr` | Event Viewer |
| `mstsc` | Remote Desktop |
