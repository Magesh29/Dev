<#
.SYNOPSIS
  Creates team-reviewed Features and User Stories in Azure DevOps Server under an existing Epic,
  ready to send to the PO for approval.

.DESCRIPTION
  Reads output/EPIC-<id>/ado-workitems.json (produced by /06-create-in-ado).
  Without -Execute it only shows the plan (dry run) and creates nothing.
  With -Execute it asks you to type 'confirm', then creates the items.

  Safety:
  - Refuses to run unless 05-review.md shows "Verdict: Ready for PO review".
  - Reuses Features that already exist under the Epic (e.g. created by a BA) when they have an adoId.
  - Tags everything AI-Generated; Pending-PO-Approval.
  - Skips items that already have an adoId, or whose title already exists under the same parent.
  - Skips stories flagged needsClarification.
  - Writes each new ID back to the JSON file immediately, so re-running never duplicates.
  - Never updates or deletes existing work items.

.EXAMPLE
  .\scripts\New-AdoWorkItems.ps1 -EpicId 48213            # dry run
  .\scripts\New-AdoWorkItems.ps1 -EpicId 48213 -Execute   # create after typing 'confirm'
#>
param(
    [Parameter(Mandatory)] [int] $EpicId,
    [switch] $Execute
)

. (Join-Path $PSScriptRoot 'AdoCommon.ps1')
$cfg  = Get-AdoConfig
$root = Split-Path $PSScriptRoot -Parent
$dir  = Join-Path $root "output\EPIC-$EpicId"
$jsonPath    = Join-Path $dir 'ado-workitems.json'
$reviewPath  = Join-Path $dir '05-review.md'
$logPath     = Join-Path $dir '06-ado-created.md'

# ---------- Gate checks ----------
if (-not (Test-Path $reviewPath))  { throw "Missing $reviewPath - run /05-review-stories first." }
if (-not (Test-Path $jsonPath))    { throw "Missing $jsonPath - run /06-create-in-ado in Copilot first." }

$review = Get-Content -Raw -Encoding UTF8 -Path $reviewPath
if ($review -notmatch '(?im)^[\s*#-]*Verdict:\s*\**\s*Ready for PO review') {
    throw "Review gate not passed: 05-review.md does not show 'Verdict: Ready for PO review'. Fix the stories and re-run /05-review-stories."
}

$data = Get-Content -Raw -Encoding UTF8 -Path $jsonPath | ConvertFrom-Json
if ([int]$data.epicId -ne $EpicId) { throw "ado-workitems.json is for Epic $($data.epicId), not $EpicId." }

$epic = Get-AdoWorkItem -Cfg $cfg -Id $EpicId
if ($epic.fields.'System.WorkItemType' -ne $cfg.workItemTypes.epic) {
    throw "Work item $EpicId is not an $($cfg.workItemTypes.epic)."
}

function Save-Json { ConvertTo-Json -InputObject $data -Depth 20 | Set-Content -Path $jsonPath -Encoding UTF8 }
function Has-Id($item) { ($item.PSObject.Properties.Name -contains 'adoId') -and $item.adoId }
function Get-Opt($item, $name, $default) {
    if (($item.PSObject.Properties.Name -contains $name) -and $null -ne $item.$name -and "$($item.$name)" -ne '') { $item.$name } else { $default }
}

# ---------- Build plan ----------
$epicChildTitles = @(Get-AdoChildren -Cfg $cfg -ParentId $EpicId | ForEach-Object { $_.Title })
$plan = @()
foreach ($feat in $data.features) {
    $fAction = 'Create'
    if (Has-Id $feat) { $fAction = "Exists (#$($feat.adoId)) - stories go under it" }
    elseif ($epicChildTitles -contains $feat.title) { $fAction = 'Skip - title already exists under Epic' }
    $plan += [pscustomobject]@{ LocalId = $feat.localId; Type = 'Feature'; Title = $feat.title; Parent = "Epic $EpicId"; Points = ''; Action = $fAction }

    $featChildTitles = @()
    if (Has-Id $feat) { $featChildTitles = @(Get-AdoChildren -Cfg $cfg -ParentId ([int]$feat.adoId) | ForEach-Object { $_.Title }) }

    foreach ($st in $feat.stories) {
        $sAction = 'Create'
        if (Has-Id $st) { $sAction = "Skip - already created (#$($st.adoId))" }
        elseif ((Get-Opt $st 'needsClarification' $false) -eq $true) { $sAction = 'Skip - Needs-Clarification' }
        elseif ($featChildTitles -contains $st.title) { $sAction = 'Skip - title already exists under Feature' }
        elseif ($fAction -like 'Skip - title*') { $sAction = 'Skip - parent Feature not created' }
        $plan += [pscustomobject]@{ LocalId = $st.localId; Type = 'Story'; Title = $st.title; Parent = $feat.localId; Points = (Get-Opt $st 'storyPoints' ''); Action = $sAction }
    }
}

$plan | Format-Table -AutoSize -Wrap
$toCreate = @($plan | Where-Object { $_.Action -eq 'Create' })
Write-Host ("Epic {0}: '{1}'" -f $EpicId, $epic.fields.'System.Title')
Write-Host ("To create: {0} Features, {1} Stories. Skipped: {2}" -f `
    @($toCreate | Where-Object Type -eq 'Feature').Count, @($toCreate | Where-Object Type -eq 'Story').Count, ($plan.Count - $toCreate.Count))

if (-not $Execute) {
    Write-Host "`nDRY RUN - nothing was created. Re-run with -Execute to create these items." -ForegroundColor Yellow
    return
}
if ($toCreate.Count -eq 0) { Write-Host 'Nothing to create.'; return }

$answer = Read-Host "`nType 'confirm' to create $($toCreate.Count) work items in ADO"
if ($answer -ne 'confirm') { Write-Host 'Cancelled. Nothing was created.'; return }

# ---------- Create ----------
$created = @()
$area = $cfg.defaults.areaPath
$iter = $cfg.defaults.iterationPath

foreach ($feat in $data.features) {
    $fPlan = $plan | Where-Object { $_.LocalId -eq $feat.localId -and $_.Type -eq 'Feature' }
    if ($fPlan.Action -eq 'Create') {
        $fields = @{
            'System.Title'         = $feat.title
            'System.Description'   = (Get-Opt $feat 'description' '')
            'System.AreaPath'      = (Get-Opt $feat 'areaPath' $area)
            'System.IterationPath' = (Get-Opt $feat 'iterationPath' $iter)
            'System.Tags'          = (Get-Opt $feat 'tags' 'AI-Generated; Pending-PO-Approval')
        }
        $fields[$cfg.fields.priority] = (Get-Opt $feat 'priority' $null)
        $newId = New-AdoWorkItem -Cfg $cfg -Type $cfg.workItemTypes.feature -Fields $fields -ParentId $EpicId
        if ($feat.PSObject.Properties.Name -contains 'adoId') { $feat.adoId = $newId } else { $feat | Add-Member -NotePropertyName adoId -NotePropertyValue $newId }
        Save-Json
        $created += [pscustomobject]@{ LocalId = $feat.localId; AdoId = $newId; Type = 'Feature'; Title = $feat.title; ParentAdoId = $EpicId }
        Write-Host "Created Feature $($feat.localId) -> #$newId"
    }

    foreach ($st in $feat.stories) {
        $sPlan = $plan | Where-Object { $_.LocalId -eq $st.localId -and $_.Type -eq 'Story' }
        if ($sPlan.Action -ne 'Create') { continue }
        if (-not (Has-Id $feat)) { Write-Host "Skipping $($st.localId): parent Feature has no ADO ID"; continue }
        $fields = @{
            'System.Title'         = $st.title
            'System.Description'   = (Get-Opt $st 'description' '')
            'System.AreaPath'      = (Get-Opt $st 'areaPath' $area)
            'System.IterationPath' = (Get-Opt $st 'iterationPath' $iter)
            'System.Tags'          = (Get-Opt $st 'tags' 'AI-Generated; Pending-PO-Approval')
        }
        $fields[$cfg.fields.acceptanceCriteria] = (Get-Opt $st 'acceptanceCriteria' '')
        $fields[$cfg.fields.storyPoints]        = (Get-Opt $st 'storyPoints' $null)
        $fields[$cfg.fields.priority]           = (Get-Opt $st 'priority' $null)
        $newId = New-AdoWorkItem -Cfg $cfg -Type $cfg.workItemTypes.story -Fields $fields -ParentId ([int]$feat.adoId)
        if ($st.PSObject.Properties.Name -contains 'adoId') { $st.adoId = $newId } else { $st | Add-Member -NotePropertyName adoId -NotePropertyValue $newId }
        Save-Json
        $created += [pscustomobject]@{ LocalId = $st.localId; AdoId = $newId; Type = 'User Story'; Title = $st.title; ParentAdoId = [int]$feat.adoId }
        Write-Host "Created Story $($st.localId) -> #$newId"
    }
}

# ---------- Log ----------
$lines = @("# Created in Azure DevOps - EPIC-$EpicId", '', "Run on: $(Get-Date -Format 'yyyy-MM-dd HH:mm') by $env:USERNAME", '',
           '| Local ID | ADO ID | Type | Title | Parent ADO ID | Link |', '|---|---|---|---|---|---|')
$projSeg = [uri]::EscapeDataString($cfg.project)
$lines += $created | ForEach-Object { "| $($_.LocalId) | $($_.AdoId) | $($_.Type) | $($_.Title -replace '\|','/') | $($_.ParentAdoId) | $($cfg.collectionUrl)/$projSeg/_workitems/edit/$($_.AdoId) |" }
$skipped = @($plan | Where-Object { $_.Action -ne 'Create' })
if ($skipped.Count -gt 0) {
    $lines += @('', '## Skipped', '', '| Local ID | Type | Reason |', '|---|---|---|')
    $lines += $skipped | ForEach-Object { "| $($_.LocalId) | $($_.Type) | $($_.Action) |" }
}
Add-Content -Path $logPath -Value ($lines -join "`r`n") -Encoding UTF8
Write-Host "`nDone. Created $($created.Count) work items. Log: $logPath"
Write-Host "Now tell Copilot 'done' so it copies the ADO IDs into 02-user-stories.md and builds the PO walkthrough pack."
