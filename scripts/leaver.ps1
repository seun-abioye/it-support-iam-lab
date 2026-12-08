<#
.SYNOPSIS
  Offboards a leaver in Microsoft Entra ID: blocks sign-in, revokes sessions,
  and removes assigned group memberships. For a personal lab tenant only.

.DESCRIPTION
  Runs in Azure Cloud Shell (PowerShell). Uses the Cloud Shell sign-in through
  Invoke-AzRestMethod to call the Microsoft Graph API.
  Does not delete the user; deletion happens after the retention period.

.EXAMPLE
  ./leaver.ps1 -Alias "riley.hughes"
#>
param(
    [Parameter(Mandatory)] [string] $Alias,
    [string] $Domain   # optional: defaults to the tenant's default domain
)

$graph = 'https://graph.microsoft.com/v1.0'

function Invoke-Graph($Method, $Path, $Body) {
    $params = @{ Method = $Method; Uri = "$graph$Path" }
    if ($Body) { $params.Payload = ($Body | ConvertTo-Json -Depth 5) }
    $r = Invoke-AzRestMethod @params
    if ($r.StatusCode -ge 300) { throw "Graph $Method $Path failed ($($r.StatusCode)): $($r.Content)" }
    if ($r.Content) { $r.Content | ConvertFrom-Json }
}

if (-not $Domain) {
    $Domain = ((Invoke-Graph GET '/domains').value | Where-Object isDefault).id
}

$user = Invoke-Graph GET "/users/$Alias@$Domain`?`$select=id,displayName"
Write-Host "Offboarding $($user.displayName)..."

# 1. Block sign-in (stops new sign-ins)
Invoke-Graph PATCH "/users/$($user.id)" @{ accountEnabled = $false } | Out-Null
Write-Host "1. Sign-in blocked."

# 2. Revoke sessions (ends sign-ins the user already has open)
Invoke-Graph POST "/users/$($user.id)/revokeSignInSessions" | Out-Null
Write-Host "2. Sessions revoked."

# 3. Remove assigned group memberships (dynamic groups are skipped: their rules control membership)
$groups = (Invoke-Graph GET "/users/$($user.id)/memberOf/microsoft.graph.group?`$select=id,displayName,groupTypes").value
foreach ($g in $groups) {
    if ($g.groupTypes -contains 'DynamicMembership') {
        Write-Host "   Skipped dynamic group: $($g.displayName)"
        continue
    }
    Invoke-Graph DELETE "/groups/$($g.id)/members/$($user.id)/`$ref" | Out-Null
    Write-Host "3. Removed from: $($g.displayName)"
}
if (-not $groups) { Write-Host "3. No group memberships to remove." }

Write-Host "Done. Next: remove licences, handle the mailbox per policy, record the ticket."
