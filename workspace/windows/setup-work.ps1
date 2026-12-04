<#
.SYNOPSIS
    Inicializa um repositório privado de trabalho em dev\work e expõe as skills aos agentes.

.DESCRIPTION
    A pasta work\ vem do clone do dev com .gitkeep e desktop.ini, então `git clone` não funciona.
    O script faz init + remote + fetch + checkout, sem sobrescrever arquivos locais: se algum
    arquivo versionado já existir na pasta, ele para e lista os conflitos.
    Depois cria junctions de cada subpasta de work\skills e ia\skills (se existirem) em
    ~\.agents\skills (Codex) e ~\.claude\skills (Claude Code).
    Se work\ já for um repositório, apenas atualiza as junctions.

.EXAMPLE
    pwsh -NoProfile -File .\workspace\windows\setup-work.ps1 -Url <url-do-repositorio-privado>

.EXAMPLE
    pwsh -NoProfile -File .\workspace\windows\setup-work.ps1 -SkillsOnly
#>
[CmdletBinding()]
param(
    [string]$Url,
    [string]$Branch = 'main',
    [switch]$SkillsOnly,
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
)

$ErrorActionPreference = 'Stop'
$work = Join-Path $Root 'work'

function Invoke-Git {
    & git @args
    if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') falhou (código $LASTEXITCODE)" }
}

function Initialize-WorkRepo {
    if (-not (Test-Path $work)) { New-Item -ItemType Directory $work | Out-Null }

    if (Test-Path (Join-Path $work '.git')) {
        $origin = git -C $work remote get-url origin 2>$null
        Write-Host "work\ já é um repositório (origin: $origin). Nada a inicializar."
        return
    }
    if (-not $Url) { throw 'Informe -Url com o endereço do repositório privado, ou use -SkillsOnly.' }

    Invoke-Git -C $work init -b $Branch
    Invoke-Git -C $work remote add origin $Url
    Invoke-Git -C $work fetch origin

    git -C $work rev-parse --verify --quiet "refs/remotes/origin/$Branch" | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "O remoto não tem a branch '$Branch' (repositório vazio?). Repositório inicializado sem checkout."
        return
    }

    $conflicts = git -C $work ls-tree -r --name-only "origin/$Branch" |
        Where-Object { Test-Path -LiteralPath (Join-Path $work $_) }
    if ($conflicts) {
        Write-Warning "Estes arquivos já existem em work\ e seriam sobrescritos:"
        $conflicts | ForEach-Object { Write-Warning "  $_" }
        throw "Renomeie ou remova esses arquivos e rode: git -C `"$work`" checkout -t origin/$Branch"
    }

    Invoke-Git -C $work checkout -t "origin/$Branch"
    Write-Host "Checkout de origin/$Branch concluído em work\."
}

function Set-SkillJunctions {
    $sources = @((Join-Path $work 'skills'), (Join-Path $Root 'ia\skills')) | Where-Object { Test-Path $_ }
    if (-not $sources) { Write-Host 'Nenhuma pasta de skills encontrada.'; return }

    $targets = @((Join-Path $env:USERPROFILE '.agents\skills'), (Join-Path $env:USERPROFILE '.claude\skills'))
    foreach ($dir in $targets) { New-Item -ItemType Directory -Force $dir | Out-Null }

    foreach ($skill in $sources | ForEach-Object { Get-ChildItem $_ -Directory }) {
        foreach ($dir in $targets) {
            $link = Join-Path $dir $skill.Name
            $existing = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
            if (-not $existing) {
                New-Item -ItemType Junction -Path $link -Target $skill.FullName | Out-Null
                Write-Host "criada   $link -> $($skill.FullName)"
            } elseif ($existing.LinkType -eq 'Junction' -and "$($existing.Target)" -eq $skill.FullName) {
                Write-Host "ok       $link"
            } else {
                Write-Warning "ignorada $link já existe e não aponta para $($skill.FullName)"
            }
        }
    }
}

if (-not $SkillsOnly) { Initialize-WorkRepo }
Set-SkillJunctions
