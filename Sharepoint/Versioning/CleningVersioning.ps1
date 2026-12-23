
###### Get-Module Microsoft.Online.SharePoint.PowerShell -ListAvailable
###### Uninstall-Module -Name Microsoft.Online.SharePoint.PowerS… -AllVersions -Force
###### uninstall-Modlue -

#########https://chatgpt.com/share/6ad092b8-8b2c-83eb-ac71-04530945e1bb


##############################################
#1 LOGIN

$TenantId = "5b5ce690-c127-44b6-bfec-2df9a337fbb1"
$ClientId = "93059635-7ec4-4c8a-a999-a993c62cdfad"

#---- ONE-TIME SETUP (run once, then comment out) --------------------------
# 1. Create a self-signed certificate in your user certificate store and export the public part (.cer)
# $cert = New-SelfSignedCertificate -Subject "CN=SPO-VersionCleanup" `
#     -CertStoreLocation "Cert:\CurrentUser\My" -KeyExportPolicy Exportable `
#     -KeySpec Signature -KeyLength 2048 -HashAlgorithm SHA256 -NotAfter (Get-Date).AddYears(2)
# Export-Certificate -Cert $cert -FilePath "C:\Temp\SPO-VersionCleanup.cer"
# $cert.Thumbprint     # copy this into $Thumbprint below
#
# 2. Entra admin center > App registrations > (this ClientId) > Certificates & secrets
#    > Certificates > Upload certificate > C:\Temp\SPO-VersionCleanup.cer
# 3. API permissions > Add > SharePoint > Application permissions > Sites.FullControl.All
#    > Grant admin consent
#---------------------------------------------------------------------------

$Thumbprint = "<CERT-THUMBPRINT>"   # cert must be in Cert:\CurrentUser\My on this machine

# Connect to SharePoint Online Admin with the certificate (no password / secret)
Connect-SPOService -Url "https://eeft-admin.sharepoint.com" `
    -ClientId $ClientId -TenantId $TenantId -CertificateThumbprint $Thumbprint

Write-Host "Connected to SPO admin with certificate" -ForegroundColor Green

#2  Check the configured versioning policy first
Import-Module Microsoft.Online.SharePoint.PowerShell `
    -UseWindowsPowerShell
Import-Module Microsoft.Online.SharePoint.PowerShell


# Connect to SharePoint Online Admin
Connect-SPOService -Url https://eeft-admin.sharepoint.com
#####################################################

Import-Module Microsoft.Online.SharePoint.PowerShell

Connect-SPOService -Url "https://eeft-admin.sharepoint.com"
Connect-SPOService -Url "https://eefteur-admin.sharepoint.com"

Connect-SPOService `
    -Url "https://eeft-admin.sharepoint.com" `
    -UseSystemBrowser $true



Import-Csv -Path "C:\temp\CLEANING-SP\ClearingVersionsites.csv" | Get-Member -MemberType NoteProperty
$Sites = Get-Content -Path "C:\temp\CLEANING-SP\ClearingVersionsites.csv"


$Sites = @(
    "https://eeft.sharepoint.com/sites/EquipoComplianceES",
    "https://eeft.sharepoint.com/sites/EMSPIOperations",
    "https://eeft.sharepoint.com/sites/EEFTEMEA",
    "https://eeft.sharepoint.com/sites/XE",
    "https://eeft.sharepoint.com/sites/Epay",
	"https://eeft.sharepoint.com/sites/marketingde",
    "https://eeft.sharepoint.com/sites/dolphinitandsupport",
    "https://eeft.sharepoint.com/sites/Ria-Germany-Dept",
    "https://eeft.sharepoint.com/sites/BrandComms",
    "https://eeft.sharepoint.com/sites/Ria-UnitedKingdom-Dept"
)

foreach ($SiteUrl in $Sites) {

    Write-Host "Starting cleanup: $SiteUrl" -ForegroundColor Cyan

    try {
        New-SPOSiteFileVersionBatchDeleteJob `
            -Identity $SiteUrl `
            -MajorVersionLimit 29 `
            -MajorWithMinorVersionsLimit 0 `
            -Confirm:$false `
            -ErrorAction Stop

        Write-Host "Job queued successfully." -ForegroundColor Green
    }
    catch {
        Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    }

    Start-Sleep -Seconds 5
}

## Start monitor them separately##

$Results = foreach ($SiteURL in $Sites) {

    $job = Get-SPOSiteFileVersionBatchDeleteJobProgress -Identity $SiteURL

    $Status = if ($job.Status -eq "CompleteSuccess") {
        "`e[32m$($job.Status)`e[0m"
    }
    elseif ($job.Status -match "Failed|Error") {
        "`e[31m$($job.Status)`e[0m"
    }
    elseif ($job.Status -match "Running|InProgress") {
        "`e[33m$($job.Status)`e[0m"
    }
    else {
        $job.Status
    }

    [PSCustomObject]@{
        Site              = $SiteURL
        Status            = $job.Status
        ReleasedGB        = [math]::Round($job.StorageReleasedInBytes / 1GB, 2)
        ReleasedBytes     = $job.StorageReleasedInBytes
        FilesProcessed    = $job.FilesProcessed
        VersionsDeleted   = $job.VersionsDeleted
        VersionsProcessed = $job.VersionsProcessed
        #ValueType         = $job.StorageReleasedInBytes.GetType().FullName
    }
    Start-Sleep -Seconds 5
}

$Results | Format-Table -AutoSize

######END MONITORING ############### 



########### OLD SCRIPT SIMPLER BUT WORK  ###################

Import-Module Microsoft.Online.SharePoint.PowerShell
Connect-SPOService -Url https://eeft-admin.sharepoint.com

$SiteURL = "https://eeft.sharepoint.com/sites/EquipoComplianceES"

New-SPOSiteFileVersionBatchDeleteJob -Identity $SiteUrl -MajorVersionLimit 100 -MajorWithMinorVersionsLimit 0 # start the job 

Get-SPOSiteFileVersionBatchDeleteJobProgress -Identity $SiteUrl


$job = Get-SPOSiteFileVersionBatchDeleteJobProgress -Identity $SiteUrl

$releasedGB = [math]::Round($job.StorageReleasedInBytes / 1GB, 4)
"Storage released: $releasedGB GB"

########### OLD SCRIPT SIMPLER BUT WORK  ###################


$reportUrl = "C:\temp\VersionReport_atomas.csv"
$Sites_ = "https://eeft.sharepoint.com/sites/InternationalComms"
New-SPOSiteFileVersionExpirationReportJob -Identity $Sites_ -ReportUrl $reportUrl -Confirm:$false