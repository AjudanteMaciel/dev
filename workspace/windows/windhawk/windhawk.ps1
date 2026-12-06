param(
    [ValidateSet('Status', 'Pull', 'Push')]
    [string]$Mode = 'Status'
)

# Inventário do Windhawk: mods instalados, se estão ativos e as configurações de
# cada um (mods.json), além do código dos mods locais (mods/*.wh.cpp).
# Pull lê o registro sem precisar de administrador. Push grava em HKLM e precisa
# de um PowerShell como administrador; os mods têm de estar instalados antes.

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$inventory = Join-Path $root 'mods.json'
$sources = Join-Path $root 'mods'
$registry = 'HKLM:\SOFTWARE\Windhawk\Engine\Mods'
$modsSource = Join-Path $env:ProgramData 'Windhawk\ModsSource'
# Mods de diagnóstico ou de teste não entram no inventário.
$skip = '-debug$|^local@new-mod$'

function Get-LocalInventory {
    if (-not (Test-Path $registry)) { throw 'Windhawk não encontrado neste PC.' }
    $mods = [ordered]@{}
    foreach ($key in Get-ChildItem $registry | Sort-Object PSChildName) {
        $id = $key.PSChildName
        if ($id -match $skip) { continue }
        $props = Get-ItemProperty $key.PSPath
        $settings = [ordered]@{}
        $settingsKey = Join-Path $key.PSPath 'Settings'
        if (Test-Path $settingsKey) {
            $item = Get-Item $settingsKey
            foreach ($name in $item.GetValueNames() | Sort-Object) {
                $value = $item.GetValue($name)
                if ($value -is [string] -and $value -eq '') { continue }
                $settings[$name] = $value
            }
        }
        $mods[$id] = [ordered]@{
            version  = $props.Version
            enabled  = -not $props.Disabled
            local    = $id.StartsWith('local@')
            settings = $settings
        }
    }
    $mods
}

$local = Get-LocalInventory

if ($Mode -eq 'Pull') {
    New-Item -ItemType Directory -Path $sources -Force | Out-Null
    $json = $local | ConvertTo-Json -Depth 5
    if (-not (Test-Path $inventory) -or (Get-Content -Raw $inventory).Trim() -cne $json.Trim()) {
        Set-Content -Path $inventory -Value $json -Encoding utf8
        Write-Host 'Pull: windhawk\mods.json'
    }
    foreach ($id in $local.Keys | Where-Object { $local[$_].local }) {
        $src = Join-Path $modsSource "$id.wh.cpp"
        $dst = Join-Path $sources ($id.Substring(6) + '.wh.cpp')
        if (-not (Test-Path $src)) { Write-Warning "Código ausente: $src"; continue }
        if ((Test-Path $dst) -and (Get-FileHash $src).Hash -eq (Get-FileHash $dst).Hash) { continue }
        Copy-Item $src $dst -Force
        Write-Host "Pull: windhawk\mods\$(Split-Path -Leaf $dst)"
    }
    return
}

$saved = Get-Content -Raw $inventory | ConvertFrom-Json -AsHashtable

if ($Mode -eq 'Status') {
    foreach ($id in $saved.Keys) {
        if (-not $local.Contains($id)) { Write-Host "Não instalado: $id"; continue }
        $a = $saved[$id].settings | ConvertTo-Json -Depth 3 -Compress
        $b = $local[$id].settings | ConvertTo-Json -Depth 3 -Compress
        if ($a -cne $b -or $saved[$id].enabled -ne $local[$id].enabled) { Write-Host "Diferente: $id" }
    }
    foreach ($id in $local.Keys | Where-Object { -not $saved.Contains($_) }) { Write-Host "Só neste PC: $id" }
    return
}

# Push
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).
    IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { throw 'Push grava em HKLM: execute em um PowerShell como administrador.' }

foreach ($id in $saved.Keys) {
    $key = Join-Path $registry $id
    if (-not (Test-Path $key)) {
        Write-Warning "Instale primeiro pelo Windhawk: $id"
        continue
    }
    $settingsKey = Join-Path $key 'Settings'
    New-Item -Path $settingsKey -Force | Out-Null
    # Remove listas antigas (controlStyles[0]... etc.) antes de gravar as salvas.
    foreach ($name in (Get-Item $settingsKey).GetValueNames()) {
        Remove-ItemProperty -Path $settingsKey -Name $name
    }
    foreach ($entry in $saved[$id].settings.GetEnumerator()) {
        $type = if ($entry.Value -is [string]) { 'String' } else { 'DWord' }
        New-ItemProperty -Path $settingsKey -Name $entry.Key -Value $entry.Value -PropertyType $type -Force | Out-Null
    }
    Set-ItemProperty -Path $key -Name Disabled -Value ([int](-not $saved[$id].enabled)) -Type DWord
    Write-Host "Push: $id"
}
Write-Host 'Desative e reative cada mod no Windhawk (ou reinicie o Windhawk) para ele reler as configurações.'
