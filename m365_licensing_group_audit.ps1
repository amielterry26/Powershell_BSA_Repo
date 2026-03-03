<#
.SYNOPSIS
  Lightweight Microsoft 365 audit export (licenses + basic governance signals).

.DESCRIPTION
  Exports a CSV that helps answer common governance questions:
  - Who is enabled vs disabled?
  - Who has licenses assigned?
  - Which SKUs are in use?
  - (Optional) Which groups a user belongs to (can be heavy in large tenants)
  - Useful as a baseline report for assessments and cleanup projects

.REQUIREMENTS
  Module: Microsoft.Graph
  Install: Install-Module Microsoft.Graph -Scope CurrentUser
#>

[CmdletBinding()]
param(
    [switch]$IncludeGroups,
    [string]$OutPath = (Join-Path $PWD ("m365_audit_" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".csv"))
)

function Write-Plan($msg) { Write-Host "[PLAN] $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "[ OK ] $msg" -ForegroundColor Green }
function Write-Warn($msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }

Write-Plan "Connecting to Microsoft Graph..."
Connect-MgGraph -Scopes @(
    "User.Read.All",
    "Directory.Read.All"
) | Out-Null
Write-Ok "Connected."

Write-Plan "Pulling subscribed SKUs (license names)..."
$skus = Get-MgSubscribedSku -All
$skuMap = @{}
foreach ($s in $skus) { $skuMap[$s.SkuId.Guid] = $s.SkuPartNumber }

Write-Plan "Pulling users..."
# NOTE: signInActivity requires additional permissions in many tenants.
$users = Get-MgUser -All -Property "id,displayName,userPrincipalName,accountEnabled,userType"

Write-Plan "Building report..."
$rows = New-Object System.Collections.Generic.List[object]

foreach ($u in $users) {
    # License details
    $licenseDetails = @()
    try {
        $ld = Get-MgUserLicenseDetail -UserId $u.Id -ErrorAction Stop
        foreach ($x in $ld) {
            $skuName = $skuMap[$x.SkuId.Guid]
            if (-not $skuName) { $skuName = $x.SkuId.Guid }
            $licenseDetails += $skuName
        }
    } catch {
        # If license detail fails, just continue with empty
    }

    # Optional: groups (can be slow)
    $groupNames = @()
    if ($IncludeGroups) {
        try {
            $memberships = Get-MgUserMemberOf -UserId $u.Id -All -ErrorAction Stop
            foreach ($m in $memberships) {
                if ($m.AdditionalProperties."@odata.type" -eq "#microsoft.graph.group") {
                    $gn = $m.AdditionalProperties.displayName
                    if ($gn) { $groupNames += $gn }
                }
            }
        } catch {
            Write-Warn "Group lookup failed for $($u.UserPrincipalName): $($_.Exception.Message)"
        }
    }

    $rows.Add([pscustomobject]@{
        DisplayName       = $u.DisplayName
        UPN               = $u.UserPrincipalName
        AccountEnabled    = $u.AccountEnabled
        UserType          = $u.UserType
        LicenseCount      = $licenseDetails.Count
        Licenses          = ($licenseDetails -join "; ")
        GroupCount        = $groupNames.Count
        Groups            = ($groupNames -join "; ")
    })
}

Write-Plan "Exporting CSV: $OutPath"
$rows | Export-Csv -NoTypeInformation -Path $OutPath

Disconnect-MgGraph | Out-Null
Write-Ok "Done."