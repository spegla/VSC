



Import-Module Microsoft.Online.SharePoint.PowerShell

$AdminUrl = "https://eeft-admin.sharepoint.com"
$SiteUrl  = "https://eeft.sharepoint.com/sites/riahub-Dept-AOB-Flow"
$SiteName = "riahub-Dept-AOB-Flow"
$Owner    = "nmacesic_cloud@eeft.onmicrosoft.com"

Connect-SPOService -Url $AdminUrl

New-SPOSite `
    -Url $SiteUrl `
    -Title $SiteName `
    -Owner $Owner `
    -TimeZoneId 2 ` # Sets the regional time zone to London (GMT / BST with automatic daylight saving)
    -Template "SITEPAGEPUBLISHING#0" `#Communication Site
    -StorageQuota 105222 `
    -LocaleId 1033 ` # Sets the regional locale to English (United Kingdom)2057 so dates default to DD/MM/YYYY (change to 1033 if you prefer MM/DD/YYYY)
    -NoWait #Returns your PowerShell prompt immediately while SharePoint finishes 
    
