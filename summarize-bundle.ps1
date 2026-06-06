param(
    [string]$BundlePath = ""
)

$ErrorActionPreference = "Stop"

function Get-PropertyValue {
    param(
        [object]$Object,
        [string]$Name
    )

    if ($null -eq $Object) {
        return $null
    }

    $property = $Object.PSObject.Properties[$Name]
    if ($null -eq $property) {
        return $null
    }

    return $property.Value
}

function Resolve-BundlePath {
    param([string]$Path)

    if (-not [string]::IsNullOrWhiteSpace($Path)) {
        if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
            throw "Bundle file not found: $Path"
        }

        return (Resolve-Path -LiteralPath $Path).Path
    }

    $matches = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter "*.bundle.json" -File | Sort-Object LastWriteTime -Descending)
    if ($matches.Count -eq 0) {
        throw "No *.bundle.json file found in $PSScriptRoot"
    }

    if ($matches.Count -gt 1) {
        Write-Warning "Multiple bundle files found. Using newest file: $($matches[0].Name)"
    }

    return $matches[0].FullName
}

function Get-DisplayName {
    param([object]$Object)

    $nonfunctionalFields = Get-PropertyValue $Object "nonfunctional_fields"
    $name = Get-PropertyValue $nonfunctionalFields "name"

    if ([string]::IsNullOrWhiteSpace([string]$name)) {
        return "(unnamed)"
    }

    return [string]$name
}

$resolvedPath = Resolve-BundlePath -Path $BundlePath
$bundle = Get-Content -Raw -LiteralPath $resolvedPath | ConvertFrom-Json
$objectContainer = Get-PropertyValue $bundle "objects"

if ($null -eq $objectContainer) {
    throw "The bundle does not contain an objects collection."
}

$objects = @($objectContainer.PSObject.Properties | ForEach-Object { $_.Value })
$workflows = @($objects | Where-Object { (Get-PropertyValue $_ "type") -eq "workflow" })
$triggers = @($objects | Where-Object { (Get-PropertyValue $_ "type") -eq "trigger" })
$actions = @(
    $objects |
        Where-Object { (Get-PropertyValue $_ "type") -eq "action" } |
        ForEach-Object {
            $fields = Get-PropertyValue $_ "fields"
            Get-PropertyValue $fields "ref"
        } |
        Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } |
        Sort-Object -Unique
)

Write-Output "Bundle: $(Split-Path -Leaf $resolvedPath)"
Write-Output "Exported: $(Get-PropertyValue $bundle "exportedAt")"
Write-Output "Version: $(Get-PropertyValue $bundle "version")"
Write-Output "Objects: $($objects.Count)"
Write-Output ""

Write-Output "Object types:"
$objects |
    Group-Object { Get-PropertyValue $_ "type" } |
    Sort-Object Name |
    ForEach-Object {
        Write-Output ("  - {0}: {1}" -f $_.Name, $_.Count)
    }

if ($workflows.Count -gt 0) {
    Write-Output ""
    Write-Output "Workflows:"
    foreach ($workflow in $workflows) {
        $fields = Get-PropertyValue $workflow "fields"
        $tasks = Get-PropertyValue $fields "tasks"
        $taskCount = if ($null -eq $tasks) { 0 } else { @($tasks).Count }
        Write-Output ("  - {0} ({1} tasks)" -f (Get-DisplayName $workflow), $taskCount)
    }
}

if ($triggers.Count -gt 0) {
    Write-Output ""
    Write-Output "Triggers:"
    foreach ($trigger in $triggers) {
        $fields = Get-PropertyValue $trigger "fields"
        $enabled = Get-PropertyValue $fields "enabled"
        $status = if ($enabled -eq $true) { "enabled" } else { "disabled" }
        Write-Output ("  - {0} [{1}]" -f (Get-DisplayName $trigger), $status)
    }
}

if ($actions.Count -gt 0) {
    Write-Output ""
    Write-Output "Action references:"
    foreach ($action in $actions) {
        Write-Output "  - $action"
    }
}
