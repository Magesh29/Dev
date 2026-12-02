# Shared helpers for talking to on-premises Azure DevOps Server via its REST API.
# Works in Windows PowerShell 5.1 (built into Windows) and PowerShell 7.
# Authentication: your Windows sign-in (integrated auth) by default - no token needed.
# Optional: if your server does not accept Windows auth, set the environment variable
# ADO_PAT to a Personal Access Token for this session only (never save it in a file).

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-AdoConfig {
    $path = Join-Path $PSScriptRoot 'ado-config.json'
    if (-not (Test-Path $path)) { throw "Config not found: $path" }
    $cfg = Get-Content -Raw -Encoding UTF8 -Path $path | ConvertFrom-Json
    $cfg.collectionUrl = $cfg.collectionUrl.TrimEnd('/')
    return $cfg
}

function Invoke-Ado {
    param(
        [Parameter(Mandatory)] [string] $Method,
        [Parameter(Mandatory)] [string] $Uri,
        [object] $Body,
        [string] $ContentType = 'application/json'
    )
    $params = @{ Method = $Method; Uri = $Uri; ContentType = $ContentType }
    if ($env:ADO_PAT) {
        $token = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(":$($env:ADO_PAT)"))
        $params.Headers = @{ Authorization = "Basic $token" }
    } else {
        $params.UseDefaultCredentials = $true
    }
    if ($null -ne $Body) {
        $json = ConvertTo-Json -InputObject $Body -Depth 20
        $params.Body = [Text.Encoding]::UTF8.GetBytes($json)
    }
    try {
        return Invoke-RestMethod @params
    } catch {
        $detail = $_.ErrorDetails.Message
        throw "ADO call failed: $Method $Uri`n$($_.Exception.Message)`n$detail"
    }
}

function Get-AdoWorkItem {
    param([Parameter(Mandatory)] $Cfg, [Parameter(Mandatory)] [int] $Id, [switch] $WithRelations)
    $uri = "$($Cfg.collectionUrl)/_apis/wit/workitems/$($Id)?api-version=$($Cfg.apiVersion)"
    if ($WithRelations) { $uri += '&$expand=relations' }
    return Invoke-Ado -Method GET -Uri $uri
}

function Get-AdoChildren {
    # Returns @{ Id; Type; Title } for each direct child of a work item.
    param([Parameter(Mandatory)] $Cfg, [Parameter(Mandatory)] [int] $ParentId)
    $parent = Get-AdoWorkItem -Cfg $Cfg -Id $ParentId -WithRelations
    $rels = @()
    if ($parent.PSObject.Properties.Name -contains 'relations' -and $parent.relations) {
        $rels = @($parent.relations | Where-Object { $_.rel -eq 'System.LinkTypes.Hierarchy-Forward' })
    }
    if ($rels.Count -eq 0) { return @() }
    $ids = $rels | ForEach-Object { ($_.url -split '/')[-1] }
    $children = @()
    # The batch GET accepts up to 200 IDs per call
    for ($i = 0; $i -lt $ids.Count; $i += 200) {
        $chunk = ($ids[$i..([Math]::Min($i + 199, $ids.Count - 1))]) -join ','
        $uri = "$($Cfg.collectionUrl)/_apis/wit/workitems?ids=$chunk&fields=System.Title,System.WorkItemType&api-version=$($Cfg.apiVersion)"
        $res = Invoke-Ado -Method GET -Uri $uri
        foreach ($wi in $res.value) {
            $children += [pscustomobject]@{
                Id    = $wi.id
                Type  = $wi.fields.'System.WorkItemType'
                Title = $wi.fields.'System.Title'
            }
        }
    }
    return $children
}

function New-AdoWorkItem {
    # Creates one work item and links it as a child of ParentId. Returns the new ID.
    param(
        [Parameter(Mandatory)] $Cfg,
        [Parameter(Mandatory)] [string] $Type,
        [Parameter(Mandatory)] [hashtable] $Fields,
        [Parameter(Mandatory)] [int] $ParentId
    )
    $ops = @()
    foreach ($key in $Fields.Keys) {
        $val = $Fields[$key]
        if ($null -eq $val -or "$val" -eq '') { continue }
        $ops += @{ op = 'add'; path = "/fields/$key"; value = $val }
    }
    $ops += @{
        op    = 'add'
        path  = '/relations/-'
        value = @{
            rel = 'System.LinkTypes.Hierarchy-Reverse'
            url = "$($Cfg.collectionUrl)/_apis/wit/workItems/$ParentId"
        }
    }
    $typeSeg = [uri]::EscapeDataString($Type)
    $project = [uri]::EscapeDataString($Cfg.project)
    $uri = "$($Cfg.collectionUrl)/$project/_apis/wit/workitems/`$$($typeSeg)?api-version=$($Cfg.apiVersion)"
    $res = Invoke-Ado -Method POST -Uri $uri -Body $ops -ContentType 'application/json-patch+json'
    return [int]$res.id
}
