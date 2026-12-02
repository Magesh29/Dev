<#
.SYNOPSIS
  Reads an Epic and its existing children from Azure DevOps Server (read-only)
  and saves them to output/EPIC-<id>/epic.json for Copilot to use.

.EXAMPLE
  .\scripts\Get-AdoEpic.ps1 -EpicId 48213
#>
param([Parameter(Mandatory)] [int] $EpicId)

. (Join-Path $PSScriptRoot 'AdoCommon.ps1')
$cfg = Get-AdoConfig

$epic = Get-AdoWorkItem -Cfg $cfg -Id $EpicId -WithRelations
$type = $epic.fields.'System.WorkItemType'
if ($type -ne $cfg.workItemTypes.epic) {
    throw "Work item $EpicId is a '$type', not an '$($cfg.workItemTypes.epic)'."
}

$f = $epic.fields
function Get-Field($name) { if ($f.PSObject.Properties.Name -contains $name) { $f.$name } else { $null } }
function Get-Person($p) { if ($null -eq $p) { $null } elseif ($p -is [string]) { $p } else { $p.displayName } }

$result = [ordered]@{
    id                 = $epic.id
    title              = Get-Field 'System.Title'
    state              = Get-Field 'System.State'
    assignedTo         = Get-Person (Get-Field 'System.AssignedTo')
    createdBy          = Get-Person (Get-Field 'System.CreatedBy')
    areaPath           = Get-Field 'System.AreaPath'
    iterationPath      = Get-Field 'System.IterationPath'
    priority           = Get-Field $cfg.fields.priority
    tags               = Get-Field 'System.Tags'
    description        = Get-Field 'System.Description'
    acceptanceCriteria = Get-Field $cfg.fields.acceptanceCriteria
    children           = @(Get-AdoChildren -Cfg $cfg -ParentId $EpicId)
    fetchedOn          = (Get-Date).ToString('yyyy-MM-dd HH:mm')
}

$outDir = Join-Path (Split-Path $PSScriptRoot -Parent) "output\EPIC-$EpicId"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$outFile = Join-Path $outDir 'epic.json'
ConvertTo-Json -InputObject $result -Depth 10 | Set-Content -Path $outFile -Encoding UTF8

Write-Host "Saved Epic $EpicId '$($result.title)' with $($result.children.Count) existing children to $outFile"
