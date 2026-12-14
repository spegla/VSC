


$TenantId = "5b5ce690-c127-44b6-bfec-2df9a337fbb1"
#$ClientId = "93059635-7ec4-4c8a-a999-a993c62cdfad"
$ClientId = "92f3364e-8b6b-4e6e-927f-3c093f0342cc"
$Thumbprint = ""

Connect-SPOService `
    -Url "https://eeft-admin.sharepoint.com" `
    -TenantId $TenantId `
    -ClientId $ClientId `
    -CertificateThumbprint $Thumbprint



########################################################
# SHAREPOINT ONLINE ADMINISTRATION
# PowerShell 7 - VS Code
########################################################

$ErrorActionPreference = "Stop"

$AdminUrl = "https://eeft-admin.sharepoint.com"

########################################################
# 1. REMOVE ONEDRIVE MODULE PATHS
########################################################

$env:PSModulePath = (
    $env:PSModulePath -split ";" |
    Where-Object { $_ -notmatch "OneDrive" }
) -join ";"

########################################################
# 2. LOAD SHAREPOINT MODULE
########################################################

$ModuleName = "Microsoft.Online.SharePoint.PowerShell"

$Module = Get-Module -ListAvailable -Name $ModuleName |
    Where-Object {
        $_.Path -like "C:\Program Files\WindowsPowerShell\Modules\*"
    } |
    Sort-Object Version -Descending |
    Select-Object -First 1

if (-not $Module) {
    throw "SPO module not installed in the local Windows PowerShell module directory."
}

Import-Module -Name $Module.Path `
    -UseWindowsPowerShell `
    -ErrorAction Stop

Write-Host "SPO module loaded successfully" -ForegroundColor Green
Write-Host "Version: $($Module.Version)"
Write-Host "Path: $($Module.Path)"

########################################################
# 3. CONNECT TO SHAREPOINT ONLINE
########################################################

Connect-SPOService `
    -Url $AdminUrl `
    -UseSystemBrowser $true `
    -ErrorAction Stop

########################################################
# 4. VERIFY CONNECTION
########################################################

$Tenant = Get-SPOTenant -ErrorAction Stop

Write-Host "Connected to SharePoint Online" -ForegroundColor Green

########################################################
# 5. CHECK TENANT VERSIONING POLICY
########################################################

$Tenant |
    Select-Object `
        EnableAutoExpirationVersionTrim,
        MajorVersionLimit,
        ExpireVersionsAfterDays |
    Format-List

########################################################
# 6. CHECK SITE VERSIONING POLICY
########################################################

$SiteUrl = Read-Host "Enter SharePoint site URL"

Get-SPOSite -Identity $SiteUrl |
    Select-Object `
        Title,
        Url,
        StorageUsageCurrent,
        EnableAutoExpirationVersionTrim,
        MajorVersionLimit,
        ExpireVersionsAfterDays |
    Format-List

########################################################
# 7. CHECK VERSION DELETION JOB PROGRESS
########################################################

Get-SPOSiteFileVersionBatchDeleteJobProgress `
    -Identity $SiteUrl |
    Format-List *
