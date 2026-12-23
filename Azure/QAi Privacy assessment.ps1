
# O365-20040 - Answers for Sergio (QAi Privacy assessment, GPO-8076)
# Run with Azure CLI (az login) as someone with Reader on the storage accounts
# and Storage Blob Data Reader for the blob count (step 4).
#   az extension add --name resource-graph

az login
 
# 1) Region + replication (SKU) of saxecustomercare and transcribeaudio
az graph query -q "Resources | where type =~ 'microsoft.storage/storageaccounts' and name in~ ('saxecustomercare','transcribeaudio') | project name, location, replication=sku.name, resourceGroup, subscriptionId, id" -o table

$sa = az graph query -q "Resources | where type =~ 'microsoft.storage/storageaccounts' and name =~ 'saxecustomercare' | project id, resourceGroup, subscriptionId" --query "data[0]" | ConvertFrom-Json
az account set --subscription $sa.subscriptionId

# 2) Lifecycle rules: is the 24h WAV rule active, and what does it cover (prefix / blob types)?
az storage account management-policy show --account-name saxecustomercare -g $sa.resourceGroup -o json

# 3) Who has administrative access (incl. inherited from RG / subscription)
az role assignment list --scope $sa.id --include-inherited `
   --query "[].{Principal:principalName, Type:principalType, Role:roleDefinitionName, Scope:scope}" -o table

# 4) Blob count in the Talkdesk folder that stopped triggering the flow (30,000 per-folder trigger limit)
#    Assumes container 'audiofiles' and folder 'talkdesk_mp3_xe_global_care/'
az storage blob list --account-name saxecustomercare -c audiofiles `
   --prefix "talkdesk_mp3_xe_global_care/" --auth-mode login --num-results "*" --query "length(@)"

# 5) Is transcribeaudio used by QAi? Check whether any connection / flow points to it:
#    look for 'transcribeaudio' in the QAi solution's connection references and environment variables.

