
### install 
Install-Module Microsoft.Graph -RequiredVersion 2.42.0 -Scope AllUsers -Force -AllowClobber
Install-Module Microsoft.PowerApps.Administration.PowerShell -Scope AllUsers -Force -AllowClobber
Install-Module Microsoft.Graph -Scope CurrentUser -Force -AllowClobber

### install 

#### Import module
#Import-Module AzureAD
Import-Module Microsoft.Graph.Applications
Import-Module Microsoft.Graph.Authentication
Import-Module Microsoft.Graph.Users
Get-Command Connect-MgGraph
Connect-MgGraph -Scopes "User.Read.All"
Import-Module Microsoft.PowerApps.Administration.PowerShell
Get-Command Set-AdminFlowOwnerRole
#### Import module


Connect-MgGraph -Scopes "User.Read.All","Group.ReadWrite.All"

$UserName = '145b97ed-9f39-442e-b181-d5def315d541' #nmacesic_cloud
$UserName = '20e3f102-3a51-4183-b25c-a8a12923da4c' #_networkopsspain@euronetworldwide.com

#$UserName = '88282c1f-7647-4b02-a837-5fb4a1606400' #JRosillo_cloud@eeft.onmicrosoft.com
$EnvironmentName = 'Default-5b5ce690-c127-44b6-bfec-2df9a337fbb1' 

$FlowIds = @(
"97d0c336-6ef2-4aa3-82b4-71d997a63806",
"b7f1fb9f-c33c-498c-8b7f-f3dc0284a7d5",
"94e79a6e-325c-470a-a97f-dbb1ea49d232",
"e0126e9d-f907-4c3a-bbdc-c864a48c65c9",
"9968482b-c381-452c-b417-6e584ff959c4",
"dc961bcb-1dc7-4c3a-854c-c67efd23ff92",
"5ce2a450-e386-40f8-85f0-8ce97fbb1d02",
"954dcaeb-d45e-4e73-a592-9457762351d9",
"0ddc0cab-37f9-421a-a15c-82118de7b92a",
"4358e34d-717b-4c84-aee0-2208c4e453ce",
"d7a43b6c-2ec5-47b9-9716-b90bf2fa1b9f",
"1e4cb645-3b98-4252-bdc7-003e7b8dc5ce",
"bbdbe28f-e056-4ebb-8609-b8961f4628cc",
"773f4ade-e238-47ea-9555-d375d326e9fe",
"59e322e7-ca1f-4b17-a72a-375b3f3f2784",
"91063141-3d98-48c0-8ea8-1b45a07f39a5",
"cb59e9f7-3283-47d4-9972-fc843fc82e7e",
"277f2e08-7409-4843-a5c2-761e122f88a6",
"69530423-23dd-41a7-b13b-bba75db7d6eb",
"8d56116e-b2b0-4b9a-abf2-9ec999a2324a",
"4369e085-1d72-4dab-9dae-002ee76a7a75",
"341d49d0-328d-4d5d-91c3-48c0ad5986cf",
"27f6b8ce-5331-45ce-951d-18c83cfc2b14",
"5a5ce6e8-5663-47f5-8783-f68adf876015"
)


foreach ($Flow in $FlowIds) {
Set-AdminFlowOwnerRole -EnvironmentName $EnvironmentName -FlowName $Flow  -PrincipalObjectId $UserName -RoleName CanEdit -PrincipalType User
}


Set-AdminFlowOwnerRole `
    -EnvironmentName $EnvironmentName `
    -FlowName $Flow `
    -PrincipalObjectId $UserName `
    -RoleName CanEdit `
    -PrincipalType user


    