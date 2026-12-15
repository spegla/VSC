

Import-Module Microsoft.Online.SharePoint.PowerShell

$AdminUrl = "https://eeft-admin.sharepoint.com"
$SiteUrl  = "https://eeft.sharepoint.com/sites/LegalOnline-Contracts-PRD"
$SiteName = "LegalOnline Contracts"
$Owner    = "nmacesic_cloud@eeft.onmicrosoft.com"

Connect-SPOService -Url $AdminUrl

New-SPOSite `
    -Url $SiteUrl `
    -Title $SiteName `
    -Owner $Owner `
    -Template "STS#3" `
    -StorageQuota 105222
    