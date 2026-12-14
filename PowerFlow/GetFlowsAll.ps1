



########## Set-AdminFlowOwnerRole #################
Give owner rights to Flow

###LOGIN####
Connect-MgGraph -Scopes "User.Read.All","Group.ReadWrite.All"
#Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Force
Add-powerappsaccount
###LOGIN####

$UserName = 'd2631722-c4b0-4188-b125-370ccbd85c50' #nmacesic
$UserName = '145b97ed-9f39-442e-b181-d5def315d541' #nmacesic_cloud
$EnvironmentName = 'Default-5b5ce690-c127-44b6-bfec-2df9a337fbb1' 
$FlowName = '7f450f8e-4d97-4108-a566-c66bdd0212ef'

Set-AdminFlowOwnerRole -EnvironmentName $EnvironmentName -FlowName $FlowName  -PrincipalObjectId $UserName -RoleName CanEdit -PrincipalType user
Get-AdminFlow -FlowName $FlowName
##########################

########## get-adminflow #################

$CreatedBy = '03044fbe-bd2e-444f-af06-e33a9311bbc1' 
get-adminflow -CreatedBy $CreatedBy -IncludeDeleted $true | Export-Csv -Path c:\ostalo\AdminFlow_VitorCorreia.csv -NoTypeInformation

##########################


