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
