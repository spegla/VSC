# Purview retention policies: status + SharePoint sites excluded from org-wide ("All sites") policies
# Requires: ExchangeOnlineManagement module + Compliance/Retention admin role
#   Install-Module ExchangeOnlineManagement -Scope CurrentUser

Import-Module ExchangeOnlineManagement
Connect-IPPSSession     # Security & Compliance PowerShell (interactive sign-in)

# Optional: name of your global policy. Empty = every policy that targets ALL SharePoint sites.
$PolicyName = ''

$OutDir = "C:\Temp"
$Stamp  = Get-Date -Format yyyyMMdd_HHmm

#################################################################
#1 Policies + status

$policies = if ($PolicyName) {
    Get-RetentionCompliancePolicy -Identity $PolicyName -DistributionDetail
} else {
    Get-RetentionCompliancePolicy -DistributionDetail |
        Where-Object { $_.SharePointLocation.Name -contains 'All' }
}

if (-not $policies) { Write-Warning "No matching retention policy found."; return }

$status = foreach ($p in $policies) {
    $rules = Get-RetentionComplianceRule -Policy $p.Name
    [pscustomobject]@{
        Policy             = $p.Name
        Enabled            = $p.Enabled
        Mode               = $p.Mode                   # Enforce / TestWithNotifications / PendingDeletion ...
        DistributionStatus = $p.DistributionStatus     # Success / Pending / Error
        DistributionErrors = ($p.DistributionResults | Where-Object { $_.ResultType -ne 'Information' } |
                              ForEach-Object { "$($_.ObjectLocation): $($_.ResultMessage)" }) -join ' | '
        Retention          = ($rules | ForEach-Object { "$($_.RetentionDuration) days, $($_.RetentionComplianceAction), $($_.ExpirationDateOption)" }) -join ' | '
        SharePoint         = $p.SharePointLocation.Name -join ', '
        SPExcludedCount    = @($p.SharePointLocationException).Count
        OneDrive           = $p.OneDriveLocation.Name -join ', '
        ODExcludedCount    = @($p.OneDriveLocationException).Count
        WhenChanged        = $p.WhenChangedUTC
        LastModifiedBy     = $p.LastModifiedBy
    }
}

Write-Host "`n=== Retention policy status ===" -ForegroundColor Cyan
$status | Format-List

#################################################################
#2 Excluded SharePoint sites (and OneDrive accounts)

$excluded = foreach ($p in $policies) {
    foreach ($loc in $p.SharePointLocationException) {
        [pscustomobject]@{ Policy = $p.Name; Type = 'SharePoint'; Site = $loc.Name; DisplayName = $loc.DisplayName }
    }
    foreach ($loc in $p.OneDriveLocationException) {
        [pscustomobject]@{ Policy = $p.Name; Type = 'OneDrive'; Site = $loc.Name; DisplayName = $loc.DisplayName }
    }
}

Write-Host "`n=== Excluded locations ($(@($excluded).Count)) ===" -ForegroundColor Cyan
$excluded | Sort-Object Policy, Type, Site | Format-Table -AutoSize

#################################################################
#3 Export

$status   | Export-Csv "$OutDir\RetentionPolicyStatus_$Stamp.csv"  -NoTypeInformation -Encoding UTF8
$excluded | Export-Csv "$OutDir\RetentionExcludedSites_$Stamp.csv" -NoTypeInformation -Encoding UTF8
"Saved: $OutDir\RetentionPolicyStatus_$Stamp.csv"
"Saved: $OutDir\RetentionExcludedSites_$Stamp.csv"

# Disconnect-ExchangeOnline -Confirm:$false
