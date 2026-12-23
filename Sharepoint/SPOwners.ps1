

# O365-20365 - List of all SharePoint / Teams sites with owners and admins,
# plus a filtered list of sites owned by epay AU / NZ users.
# Run as SharePoint Administrator. Needs: Microsoft.Online.SharePoint.PowerShell, Microsoft.Graph.Groups
#   Install-Module Microsoft.Online.SharePoint.PowerShell, Microsoft.Graph.Groups -Scope CurrentUser

$AdminUrl  = "https://eeft-admin.sharepoint.com"
$OutDir    = "$env:USERPROFILE\Downloads"
$DomainsRx = '@epayworldwide\.com\.au$|@epayworldwide\.co\.nz$'

Connect-SPOService -Url $AdminUrl
Connect-MgGraph -Scopes "Group.Read.All","User.Read.All" -NoWelcome

$sites = Get-SPOSite -Limit All -IncludePersonalSite:$false
$rows  = foreach ($s in $sites) {
    Write-Progress -Activity "Reading sites" -Status $s.Url -PercentComplete (([array]::IndexOf($sites,$s)+1)/$sites.Count*100)

    # Site collection admins (claims login -> plain UPN)
    $admins = @()
    try {
        $admins = Get-SPOUser -Site $s.Url -Limit All -ErrorAction Stop |
                  Where-Object IsSiteAdmin |
                  ForEach-Object { ($_.LoginName -split '\|')[-1] }
    } catch { $admins = @("ERROR: $($_.Exception.Message)") }

    # Microsoft 365 group owners (Teams / group-connected sites)
    $groupOwners = @()
    if ($s.GroupId -and $s.GroupId -ne [guid]::Empty) {
        try {
            $groupOwners = Get-MgGroupOwner -GroupId $s.GroupId -All -ErrorAction Stop |
                           ForEach-Object { $_.AdditionalProperties.userPrincipalName } |
                           Where-Object { $_ }
        } catch { $groupOwners = @("ERROR: $($_.Exception.Message)") }
    }

    $all = @($s.Owner) + $admins + $groupOwners | Where-Object { $_ } | Sort-Object -Unique
    [pscustomobject]@{
        Url          = $s.Url
        Title        = $s.Title
        Template     = $s.Template
        TeamsOrGroup = [bool]($s.GroupId -and $s.GroupId -ne [guid]::Empty)
        PrimaryOwner = $s.Owner
        SiteAdmins   = $admins -join '; '
        GroupOwners  = $groupOwners -join '; '
        AU_NZ_Owned  = [bool]($all | Where-Object { $_ -match $DomainsRx })
    }
}

$rows | Export-Csv "$OutDir\SharePoint_Sites_Owners_ALL.csv" -NoTypeInformation -Encoding UTF8
$rows | Where-Object AU_NZ_Owned |
        Export-Csv "$OutDir\SharePoint_Sites_Owners_AU_NZ.csv" -NoTypeInformation -Encoding UTF8

"All sites: $($rows.Count)  |  AU/NZ owned: $(($rows | Where-Object AU_NZ_Owned).Count)"
"Files saved to $OutDir"

