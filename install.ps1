[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [ValidateSet('Global', 'Project')][string]$Scope = 'Global',
    [string]$ProjectDir = (Get-Location).Path,
    [string]$Destination,
    [switch]$Force
)
$ErrorActionPreference = 'Stop'

$here = $PSScriptRoot
$skillSrc = Join-Path $here 'api-change-watch'
$cmdSrc = Join-Path $here 'commands'
if (-not (Test-Path (Join-Path $skillSrc 'SKILL.md'))) { throw "Не найден $skillSrc\SKILL.md — запускайте install.ps1 из распакованного комплекта." }

if (-not $Destination) {
    if ($Scope -eq 'Project') { $Destination = Join-Path $ProjectDir '.opencode' }
    else { $Destination = Join-Path $env:USERPROFILE '.config\opencode' }
}
$skillDst = Join-Path $Destination 'skills\api-change-watch'
$cmdDst = Join-Path $Destination 'commands'

Write-Host "Источник : $here"
Write-Host "Назначение: $Destination ($Scope)"

# --- навык ---
if ((Test-Path $skillDst) -and -not $Force) {
    Write-Warning "Навык уже установлен: $skillDst. Ничего не меняю (для перезаписи: -Force)."
}
elseif ($PSCmdlet.ShouldProcess($skillDst, 'Установить навык api-change-watch')) {
    if (Test-Path $skillDst) { Remove-Item $skillDst -Recurse -Force }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $skillDst) | Out-Null
    Copy-Item $skillSrc $skillDst -Recurse -Force
    Write-Host "  [ok] навык -> $skillDst"
}

# --- команды ---
if (Test-Path $cmdSrc) {
    New-Item -ItemType Directory -Force -Path $cmdDst | Out-Null
    foreach ($f in Get-ChildItem $cmdSrc -Filter *.md) {
        $target = Join-Path $cmdDst $f.Name
        if ((Test-Path $target) -and -not $Force) {
            Write-Warning "Команда уже есть: $($f.Name). Пропускаю (для перезаписи: -Force)."
            continue
        }
        if ($PSCmdlet.ShouldProcess($target, 'Установить команду')) {
            Copy-Item $f.FullName $target -Force
            Write-Host "  [ok] команда -> $target"
        }
    }
}

Write-Host ''
Write-Host 'Готово. Проверка: навык «Проверка изменений API (WMS)» в списке навыков; команда /api-check.'
Write-Host 'Если OpenCode уже запущен — новые файлы подхватываются без перезапуска.'
