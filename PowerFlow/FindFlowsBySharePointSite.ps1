# Finds Power Automate flows whose definition references any of the SharePoint sites below.
# Requires: Microsoft.PowerApps.Administration.PowerShell + Power Platform admin rights.

Import-Module Microsoft.PowerApps.Administration.PowerShell
Add-PowerAppsAccount

$sites = @(
    'EMEA_ROFileserver','cadoozMARKETING','Ria-Italy-Dept','SeguridadATME360','Ria-France-Dept',
    'EMEARSFileserver','EMSPIComplianceTeam','RIA_SPAIN_STORES','HRDocuments','RIA_EMEA_STORES',
    'EMSPISalesTeam','UAFileServer','EMEA_BG_Fileserver','CorporateGovernance','EMSPIMerchantServicesTeam',
    'cadoozrewardsSharepoint','ProductE-Commerce','Nordics_Department','ProjektCadooz','RPICompliance',
    'GRSITESPHOTOS','IdentityInitiative','EMSPISalesEnablementTeam','sweden_share','EEFT_HR_ATM_CAPTURE',
    'ProjectHarvey','EMSPIRiskManagementTeam','EFTEmployeeHub-Hungary','EMSPIManagementCommittee','EMSPIPOSManagementTeam'
)

# Optional: limit to one environment, e.g. 'Default-5b5ce690-c127-44b6-bfec-2df9a337fbb1'. Empty = all environments.
$onlyEnvironment = ''

$file = "C:\Temp\flows-by-site_$(Get-Date -Format yyyyMMdd_HHmm).csv"

# "/sites/<name>" not followed by more site-name characters (so EMSPISalesTeam won't match EMSPISalesTeamX)
$patterns = $sites | ForEach-Object {
    [pscustomobject]@{ Site = $_; Regex = [regex]::new("/sites/$([regex]::Escape($_.ToLower()))(?![a-z0-9_\-])") }
}

$envs = Get-AdminPowerAppEnvironment
if ($onlyEnvironment) { $envs = $envs | Where-Object EnvironmentName -eq $onlyEnvironment }

foreach ($env in $envs) {
    $flows = @(Get-AdminFlow -EnvironmentName $env.EnvironmentName | Where-Object { $_.FlowName })
    Write-Host "$($env.DisplayName): scanning $($flows.Count) flows..."
    $i = 0

    foreach ($flow in $flows) {
        $i++
        if ($i % 50 -eq 0) { Write-Host "   $i / $($flows.Count)" }

        try {
            # Single-flow call returns the full definition (triggers/actions with their site parameters)
            $full = Get-AdminFlow -EnvironmentName $env.EnvironmentName -FlowName $flow.FlowName -ErrorAction Stop
            $text = $full.Internal | ConvertTo-Json -Depth 100 -Compress
        } catch {
            Write-Warning "   Could not read $($flow.DisplayName) ($($flow.FlowName)): $_"
            continue
        }

        # Site URLs can be stored plain, URL-encoded or double-encoded
        $text = [uri]::UnescapeDataString([uri]::UnescapeDataString($text)).Replace('\/', '/').ToLower()

        $hits = $patterns | Where-Object { $_.Regex.IsMatch($text) } | ForEach-Object Site
        if ($hits) {
            Write-Host "   FOUND: $($flow.DisplayName) -> $($hits -join ', ')" -ForegroundColor Green
            [pscustomobject]@{
                FlowName    = $flow.DisplayName
                FlowId      = $flow.FlowName
                Enabled     = $flow.Enabled
                Sites       = $hits -join '; '
                CreatedBy   = $flow.CreatedBy.userId
                Environment = $env.DisplayName
                EnvId       = $env.EnvironmentName
            } | Export-Csv $file -Append -NoTypeInformation -Encoding UTF8
        }
    }
}
"Finished. Results (if any were found): $file"
