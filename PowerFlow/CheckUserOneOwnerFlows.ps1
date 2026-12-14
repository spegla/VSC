


Install-Module Microsoft.PowerApps.Administration.PowerShell -Scope CurrentUser

Add-PowerAppsAccount

$userId = "6a22e623-14d1-4d67-89ec-8f90bd454f32"
#Cristobal Sanchez csancheza@euronetworldwide.com


# Flows the user created, across all environments
Get-AdminFlow -CreatedBy $userId |
  Select-Object DisplayName, Enabled, EnvironmentName, FlowName, CreatedTime |
  Export-Csv .\created-flows.csv -NoTypeInformation

# Flows where the user has any permission (owner or co-owner)
Get-AdminFlowOwnerRole -Owner $userId |
  Export-Csv .\flow-permissions.csv -NoTypeInformation

##################################################################



$userId = "6a22e623-14d1-4d67-89ec-8f90bd454f32"   # Cristobal Sanchez
$file = "C:\Temp\csancheza-flows_$(Get-Date -Format yyyyMMdd_HHmm).csv"

foreach ($env in Get-AdminPowerAppEnvironment) {
    $flows = @(Get-AdminFlow -EnvironmentName $env.EnvironmentName | Where-Object { $_.FlowName })
    Write-Host "$($env.DisplayName): checking $($flows.Count) flows..."

    foreach ($flow in $flows) {
        Get-AdminFlowOwnerRole -EnvironmentName $env.EnvironmentName -FlowName $flow.FlowName -Owner $userId |
        ForEach-Object {
            Write-Host "   FOUND: $($flow.DisplayName)" -ForegroundColor Green
            [pscustomobject]@{
                FlowName    = $flow.DisplayName
                Role        = $_.RoleType
                Enabled     = $flow.Enabled
                Environment = $env.DisplayName
                FlowId      = $flow.FlowName
            } | Export-Csv $file -Append -NoTypeInformation
        }
    }
}
"Finished. Results (if any were found): $file"




