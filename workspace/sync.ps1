param(
    [ValidateSet('Status', 'Pull', 'Push')]
    [string]$Mode = 'Status',
    [switch]$InstallTask
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$terminal = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
if (-not (Test-Path $terminal)) {
    $terminal = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\settings.json'
}

$files = @(
    @('vscode\settings.json', (Join-Path $env:APPDATA 'Code\User\settings.json')),
    @('windows\terminal\settings.json', $terminal),
    @('windows\terminal\Microsoft.PowerShell_profile.ps1', (Join-Path $HOME 'Documents\PowerShell\Microsoft.PowerShell_profile.ps1')),
    @('windows\terminal\oh-my-posh themes\kushal.omp.json', (Join-Path $HOME '.config\oh-my-posh\kushal.omp.json')),
    @('windows\winfetch\config.ps1', (Join-Path $HOME '.config\winfetch\config.ps1')),
    @('windows\winfetch\winfetch.ps1', (Join-Path $HOME 'Documents\PowerShell\Scripts\winfetch.ps1'))
)
# PowerToys: só configurações portáteis. Logs, atualizações, históricos, caches e o
# layout aplicado por monitor (FancyZones\applied-layouts.json) ficam de fora.
$powerToys = Join-Path $env:LOCALAPPDATA 'Microsoft\PowerToys'
$powerToysRepo = Join-Path $root 'windows\powertoys'
$powerToysInclude = '^([^\\]+\\)?settings\.json$|' +
    '^Keyboard Manager\\default\.json$|' +
    '^File Locksmith\\file-locksmith-settings\.json$|' +
    '^Image Resizer\\image-resizer-settings\.json$|' +
    '^PowerRename\\power-rename-settings\.json$|' +
    '^PowerToys Run\\Settings\\PowerToysRunSettings\.json$|' +
    '^PowerToys Run\\Settings\\Plugins\\[^\\]+\\[^\\]+\.json$|' +
    '^FancyZones\\(custom-layouts|layout-hotkeys|layout-templates|default-layouts)\.json$'
$powerToysNames = foreach ($base in $powerToys, $powerToysRepo) {
    if (Test-Path -LiteralPath $base) {
        Get-ChildItem -LiteralPath $base -Recurse -File |
            ForEach-Object { $_.FullName.Substring($base.Length + 1) } |
            Where-Object { $_ -match $powerToysInclude }
    }
}
foreach ($name in $powerToysNames | Sort-Object -Unique) {
    $files += , @("windows\powertoys\$name", (Join-Path $powerToys $name), 'powertoys')
}

# Caminhos do PowerToys ficam como %LOCALAPPDATA% no repositório e são expandidos no Push.
function ConvertTo-RepoText([string]$Text) {
    [regex]::Replace($Text, '[A-Za-z]:\\\\Users\\\\[^\\"]+\\\\AppData\\\\Local(?=\\\\|")', '%LOCALAPPDATA%')
}
function ConvertTo-LocalText([string]$Text) {
    $Text.Replace('%LOCALAPPDATA%', $env:LOCALAPPDATA.Replace('\', '\\'))
}

# Campos que o PowerToys regrava sozinho a cada uso. Se só eles mudaram, o Pull não toca no
# arquivo: contador de aberturas e posição da janela do PowerToys Run, horário da última
# indexação do plugin de programas e as descrições dos plugins (a de Hora e Data traz a data de hoje).
$powerToysVolatile = @('ActivateTimes', 'WindowLeft', 'WindowTop', 'LastIndexTime', 'Description')
function Remove-VolatileKey($Node) {
    if ($Node -is [System.Collections.IList]) {
        foreach ($item in $Node) { Remove-VolatileKey $item }
    } elseif ($Node -is [System.Management.Automation.PSCustomObject]) {
        foreach ($property in @($Node.PSObject.Properties)) {
            if ($property.Name -in $powerToysVolatile) { $Node.PSObject.Properties.Remove($property.Name) }
            else { Remove-VolatileKey $property.Value }
        }
    }
}
function Test-TrivialChange([string]$Old, [string]$New) {
    try {
        $before = ConvertFrom-Json -InputObject $Old
        $after = ConvertFrom-Json -InputObject $New
    } catch {
        return $false
    }
    Remove-VolatileKey $before
    Remove-VolatileKey $after
    (ConvertTo-Json -InputObject $before -Depth 100 -Compress) -ceq (ConvertTo-Json -InputObject $after -Depth 100 -Compress)
}

if ($Mode -eq 'Push' -and (Get-Process -Name 'PowerToys' -ErrorAction SilentlyContinue)) {
    Write-Warning 'PowerToys está aberto e pode sobrescrever a configuração aplicada. Feche-o pela bandeja e execute Push de novo.'
}

if ($InstallTask) {
    $launcher = Join-Path $PSScriptRoot 'windows\sync_hidden.vbs'
    $action = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument "`"$launcher`""
    $trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Hours 1)
    Register-ScheduledTask -TaskName 'DevWorkspaceConfigPull' -Action $action -Trigger $trigger -Description 'Importa configurações locais para o repositório dev' -Force | Out-Null
    Write-Host 'Tarefa DevWorkspaceConfigPull instalada (a cada 1 hora, sem janela visível).'
    return
}

foreach ($entry in $files) {
    $repo = Join-Path $root $entry[0]
    $local = $entry[1]
    $source = if ($Mode -eq 'Push') { $repo } else { $local }
    $destination = if ($Mode -eq 'Push') { $local } else { $repo }
    if (-not (Test-Path -LiteralPath $source)) {
        if ($Mode -ne 'Status') { Write-Warning "Ausente: $source" }
        continue
    }
    if ($entry.Count -gt 2) {
        $text = [System.IO.File]::ReadAllText($source)
        $text = if ($Mode -eq 'Push') { ConvertTo-LocalText $text } else { ConvertTo-RepoText $text }
        if (Test-Path -LiteralPath $destination) {
            $current = [System.IO.File]::ReadAllText($destination)
            if ($current -ceq $text) { continue }
            if ($Mode -ne 'Push' -and (Test-TrivialChange $current $text)) { continue }
        }
        if ($Mode -eq 'Status') {
            Write-Host "Diferente: $($entry[0])"
            continue
        }
        New-Item -ItemType Directory -Path (Split-Path -Parent $destination) -Force | Out-Null
        [System.IO.File]::WriteAllText($destination, $text)
        Write-Host "$Mode`: $($entry[0])"
        continue
    }
    if ($Mode -eq 'Pull' -and $entry[0] -in @('vscode\settings.json', 'windows\terminal\settings.json', 'windows\terminal\Microsoft.PowerShell_profile.ps1')) {
        $text = [System.IO.File]::ReadAllText($source)
        if ($entry[0] -eq 'vscode\settings.json') {
            $text = [regex]::Replace($text, '(?m)^\s*// "terminal\.integrated\.defaultProfile\.windows".*\r?\n(?:\s*//.*\r?\n){5}', '')
        } elseif ($entry[0] -eq 'windows\terminal\settings.json') {
            $text = [regex]::Replace($text, '("startingDirectory"\s*:\s*)"[^"]*"', '$1"%USERPROFILE%"')
        } else {
            if ($text -match 'oh-my-posh init pwsh --config ".*\\workspace\\windos_terminal\\oh-my-posh themes\\kushal\.omp\.json"') {
                Write-Warning 'O perfil local ainda usa o caminho antigo. Execute Push uma vez para atualizar o perfil antes de importar alterações.'
                continue
            }
        }
        if ((Test-Path -LiteralPath $repo) -and [System.IO.File]::ReadAllText($repo) -ceq $text) { continue }
        New-Item -ItemType Directory -Path (Split-Path -Parent $repo) -Force | Out-Null
        [System.IO.File]::WriteAllText($repo, $text)
        Write-Host "Pull: $($entry[0])"
        continue
    }
    $changed = -not (Test-Path -LiteralPath $destination) -or
        (Get-FileHash -LiteralPath $source).Hash -ne (Get-FileHash -LiteralPath $destination).Hash
    if (-not $changed) { continue }
    if ($Mode -eq 'Status') {
        Write-Host "Diferente: $($entry[0])"
        continue
    }
    $parent = Split-Path -Parent $destination
    New-Item -ItemType Directory -Path $parent -Force | Out-Null
    Copy-Item -LiteralPath $source -Destination $destination -Force
    Write-Host "$Mode`: $($entry[0])"
}
