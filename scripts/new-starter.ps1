<#
.SYNOPSIS
  Creates a new starter in Microsoft Entra ID and adds them to a security group.
  For a personal lab tenant only.

.DESCRIPTION
  Runs in Azure Cloud Shell (PowerShell). Uses the Cloud Shell sign-in through
  Invoke-AzRestMethod to call the Microsoft Graph API, so no separate
  Connect-MgGraph sign-in or device code is needed.

.EXAMPLE
  ./new-starter.ps1 -DisplayName "Riley Hughes" -Alias "riley.hughes" `
      -Department "Sales" -JobTitle "Sales Executive" -GroupName "SG-Sales"
#>
param(
    [Parameter(Mandatory)] [string] $DisplayName,
    [Parameter(Mandatory)] [string] $Alias,
    [Parameter(Mandatory)] [string] $Department,
    [Parameter(Mandatory)] [string] $JobTitle,
    [Parameter(Mandatory)] [string] $GroupName,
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

# 1. Find the group first, so nothing is created if the group name is wrong
$filter = [uri]::EscapeDataString("displayName eq '$GroupName'")
$group = (Invoke-Graph GET "/groups?`$filter=$filter").value | Select-Object -First 1
if (-not $group) { throw "Group '$GroupName' not found." }

# 2. Random temporary password; the user must change it at first sign-in
$tempPassword = -join ((48..57) + (65..90) + (97..122) + (33, 35, 36, 37) |
    Get-Random -Count 16 | ForEach-Object { [char]$_ })

# 3. Create the user
$user = Invoke-Graph POST '/users' @{
    accountEnabled    = $true
    displayName       = $DisplayName
    mailNickname      = $Alias
    userPrincipalName = "$Alias@$Domain"
    department        = $Department
    jobTitle          = $JobTitle
    usageLocation     = 'GB'
    passwordProfile   = @{ password = $tempPassword; forceChangePasswordNextSignIn = $true }
}
Write-Host "Created $DisplayName ($Alias)."

# 4. Add to the group
Invoke-Graph POST "/groups/$($group.id)/members/`$ref" @{
    '@odata.id' = "$graph/directoryObjects/$($user.id)"
} | Out-Null
Write-Host "Added to $GroupName."

Write-Host "Temporary password: $tempPassword"
Write-Host "(Give it to the user through an approved channel. Do not screenshot it.)"
