

#Install-Module Microsoft.Online.SharePoint.PowerShell -Scope CurrentUser


Import-Module Microsoft.Online.SharePoint.PowerShell -Force

Connect-SPOService -Url https://eeft-admin.sharepoint.com

$User = "CDyrcz@euronetworldwide.com"
$User = "mstengel@euronetworldwide.com"


$OneDrive = Get-SPOSite -IncludePersonalSite $true -Limit All |
    Where-Object { $_.Owner -eq $User }

$OneDrive | Select-Object Url, Owner, StorageQuota, StorageUsageCurrent

#2. Increase to 5 TB
Set-SPOSite -Identity $OneDrive.Url `
    -StorageQuota 5242880 `
    -StorageQuotaWarningLevel 4718592



#Verify
    Get-SPOSite -Identity $OneDrive.Url |
    Select-Object Url, StorageQuota, StorageUsageCurrent