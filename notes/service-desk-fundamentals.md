# Service desk fundamentals

## ITIL 4 practices you meet every day

| Term | Meaning | Example |
|------|---------|---------|
| **Incident** | Something that was working has stopped or got worse | "Outlook won't open" |
| **Service request** | A normal request for something standard | "New starter needs an account", "Install Visio" |
| **Problem** | The underlying cause of one or more incidents | 30 users locked out every Monday: why? |
| **Known error** | A problem with a known cause and a workaround | "VPN drops on client v5.1; use v5.0 until patched" |
| **Change** | Adding, modifying or removing something that could affect services | Rolling out a new Conditional Access policy |
| **Major incident** | High impact, needs a coordinated response | Email down for the whole company |

**Incident management** restores service as fast as possible (workaround is fine).
**Problem management** finds and removes the root cause so it doesn't happen again.

## Priority = impact × urgency

| | **High urgency** | **Low urgency** |
|---|---|---|
| **High impact** (many users / critical service) | P1 Critical | P2 High |
| **Low impact** (one user, workaround exists) | P3 Medium | P4 Low |

Example: the CEO's laptop won't boot before a board meeting is low impact (one user) but high urgency, so many organisations treat VIPs as a P2. A whole floor with no network is P1.

## SLAs
- **Service Level Agreement (SLA):** the agreed target with the business, e.g. "P2: respond in 30 minutes, resolve in 8 hours"
- **Response time** = time until someone picks it up. **Resolution time** = time until it's fixed.
- SLA clocks may **pause** when a ticket is *On hold – awaiting user*
- **OLA** = internal agreement between teams (e.g. 2nd line commits to the service desk)

## Escalation
- **Functional escalation:** pass to a team with more skill (1st → 2nd → 3rd line, or to Networks, Identity…)
- **Hierarchical escalation:** involve management (SLA about to breach, VIP, complaint)
- A good escalation note says: what the user reported, what you checked, what you tried, the result, and what you need. The next engineer shouldn't have to call the user again for the same information.

## Ticket notes that make a difference
```
Issue:     User unable to connect to VPN since this morning; error "authentication failed".
Checked:   Account not locked (AD), password last changed yesterday, internet works.
Tried:     User re-entered credentials. Cleared saved credentials in VPN client. Still failing.
Finding:   VPN client still caching old password.
Fix:       Removed saved profile and re-added. Connected successfully.
Confirmed: User confirmed working at 10:42. Resolved.
```

## First-call resolution (FCR)
Fixing it during the first contact. It's a key service desk metric, but don't force a fix you're not authorised to make. A correct escalation beats a wrong fix.

## Knowledge management
If you solve something new, write or update a knowledge-base article. See [kb-article-example.md](kb-article-example.md).
