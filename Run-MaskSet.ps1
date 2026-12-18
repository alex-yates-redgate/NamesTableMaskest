<#
.SYNOPSIS
    Runs the ComplicatedSyncDemo mask set with the Data Masker for SQL Server command line.

.DESCRIPTION
    Writes a parameter file (parfile) for DataMaskerCmdLine.exe, runs the mask set,
    and fails if Data Masker returns a non-zero exit code.

    Run steps 1 to 3 in the README first, so the databases exist and staging holds
    every ClientNumber.

.PARAMETER MaskSetPath
    The mask set to run. Defaults to ComplicatedSyncDemo.DMSMaskSet next to this script.

.PARAMETER DataMaskerDir
    The Data Masker for SQL Server install folder, which holds DataMaskerCmdLine.exe.

.PARAMETER OutputDir
    Where the parfile, logs and reports go. Defaults to an output folder next to this script.

.PARAMETER DataSetsDir
    The Data Masker data sets folder. Defaults to the DataSets folder in the install folder.

.EXAMPLE
    .\Run-MaskSet.ps1

.EXAMPLE
    .\Run-MaskSet.ps1 -DataMaskerDir 'D:\Tools\Data Masker for SQL Server 7'
#>
[CmdletBinding()]
param(
    [string]$MaskSetPath = (Join-Path $PSScriptRoot 'ComplicatedSyncDemo.DMSMaskSet'),
    [string]$DataMaskerDir = 'C:\Program Files\Red Gate\Data Masker for SQL Server 7',
    [string]$OutputDir = (Join-Path $PSScriptRoot 'output'),
    [string]$DataSetsDir
)

$ErrorActionPreference = 'Stop'

$cli = Join-Path $DataMaskerDir 'DataMaskerCmdLine.exe'
if (-not (Test-Path $cli -PathType Leaf)) {
    throw "Can't find DataMaskerCmdLine.exe in '$DataMaskerDir'. Use -DataMaskerDir to point at the Data Masker install folder."
}
if (-not (Test-Path $MaskSetPath -PathType Leaf)) {
    throw "Can't find the mask set '$MaskSetPath'."
}
if (-not $DataSetsDir) {
    $DataSetsDir = Join-Path $DataMaskerDir 'DataSets'
}
if (-not (Test-Path $DataSetsDir -PathType Container)) {
    throw "Can't find the data sets folder '$DataSetsDir'. Use -DataSetsDir to set it."
}

# Data Masker needs these folders to exist.
$logDir = Join-Path $OutputDir 'Logs'
$reportsDir = Join-Path $OutputDir 'Reports'
foreach ($dir in $OutputDir, $logDir, $reportsDir) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
}

$maskSetFullPath = (Resolve-Path $MaskSetPath).Path
$parFile = Join-Path $OutputDir 'parfile.txt'

# The CLI requires all four of these keys.
@(
    "MASKINGSET=$maskSetFullPath"
    "LOGFILEDIR=$((Resolve-Path $logDir).Path)"
    "DATASETSDIR=$((Resolve-Path $DataSetsDir).Path)"
    "REPORTSDIR=$((Resolve-Path $reportsDir).Path)"
) | Set-Content -Path $parFile -Encoding ascii

Write-Host "Running mask set: $maskSetFullPath"
Write-Host "Parameter file:   $parFile"
Write-Host "Logs:             $logDir"
Write-Host "Reports:          $reportsDir"
Write-Host ''

$runStart = Get-Date
& $cli run --parfile $parFile
$exitCode = $LASTEXITCODE

# The CLI writes little to the console: the detail is in the log file for this run.
$logFile = Get-ChildItem -Path $logDir -Filter '*.log' |
    Where-Object LastWriteTime -ge $runStart |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

Write-Host ''
if ($logFile) {
    Write-Host "Log file: $($logFile.FullName)"
}
if ($exitCode -ne 0) {
    if ($logFile) {
        Write-Host 'Errors from the log:' -ForegroundColor Red
        Select-String -Path $logFile.FullName -Pattern '\[Error\]' |
            ForEach-Object { Write-Host "  $($_.Line)" -ForegroundColor Red }
    }
    throw "Data Masker failed with exit code $exitCode. Check the logs in '$logDir'."
}
Write-Host 'Mask set completed successfully.' -ForegroundColor Green
