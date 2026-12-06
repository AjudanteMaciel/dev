param(
    [switch]$Preview,
    [int]$MinAgeHours = 1
)

$ErrorActionPreference = 'Stop'

if ($MinAgeHours -lt 0) {
    throw 'MinAgeHours deve ser zero ou maior.'
}

foreach ($command in @('python', 'codex')) {
    if (-not (Get-Command $command -ErrorAction SilentlyContinue)) {
        throw "Comando não encontrado: $command"
    }
}

if (-not $Preview) {
    $chatGptApp = Get-Process -Name ChatGPT -ErrorAction SilentlyContinue |
        Where-Object { $_.Path -like '*OpenAI.Codex*' }
    if ($chatGptApp) {
        throw 'Feche completamente o aplicativo ChatGPT/Codex antes de executar a limpeza. Depois rode este arquivo novamente em um PowerShell externo.'
    }
}

$pythonCode = @'
import json
import sqlite3
import time
from pathlib import Path

db_path = Path.home() / '.codex' / 'state_5.sqlite'
if not db_path.is_file():
    raise SystemExit(f'Banco de sessões do Codex não encontrado: {db_path}')

connection = sqlite3.connect(db_path.as_uri() + '?mode=ro', uri=True)
connection.row_factory = sqlite3.Row
cutoff = int(time.time()) - int(__import__('sys').argv[1]) * 3600
rows = connection.execute(
    '''SELECT id, substr(title, 1, 100) AS title, updated_at
       FROM threads
       WHERE source = 'vscode'
         AND title LIKE '[Alethe] Time budget:%'
         AND updated_at <= ?
       ORDER BY updated_at''',
    (cutoff,),
).fetchall()
print(json.dumps([dict(row) for row in rows]))
'@

$result = $pythonCode | python - $MinAgeHours
if ($LASTEXITCODE -ne 0) {
    throw 'Falha ao consultar as sessões do Codex.'
}

$sessions = @($result | ConvertFrom-Json)

Write-Host "Chats do Alethe encontrados: $($sessions.Count)"
foreach ($session in $sessions) {
    Write-Host "$($session.id)  $($session.title)"
}

if ($Preview) {
    Write-Host 'Prévia das sessões concluída. Nenhum chat foi apagado.'
}

if (-not $Preview) {
    $failures = 0
    foreach ($session in $sessions) {
        & codex delete --force $session.id
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Apagado: $($session.id)"
        } else {
            Write-Warning "Falha ao apagar: $($session.id)"
            $failures++
        }
    }

    if ($failures -gt 0) {
        throw "$failures chat(s) não foram apagados. O catálogo não foi alterado."
    }
}

$catalogCode = @'
import sqlite3
import sys
from datetime import datetime
from pathlib import Path

base = Path.home() / '.codex'
state = sqlite3.connect((base / 'state_5.sqlite').as_uri() + '?mode=ro', uri=True)
catalog_path = base / 'sqlite' / 'codex.db'
if not catalog_path.is_file():
    raise SystemExit(f'Catálogo do Codex não encontrado: {catalog_path}')
catalog = sqlite3.connect(catalog_path.as_uri() + '?mode=ro', uri=True)
rows = catalog.execute(
    '''SELECT host_id, thread_id, substr(display_title, 1, 100)
       FROM local_thread_catalog
       WHERE source_kind = 'vscode'
         AND display_title LIKE '[Alethe] Time budget:%' '''
).fetchall()
orphans = [row for row in rows if not state.execute('SELECT 1 FROM threads WHERE id = ?', (row[1],)).fetchone()]
print(f'Entradas órfãs na barra lateral: {len(orphans)}')
for _, thread_id, title in orphans:
    print(f'{thread_id}  {title}')

if sys.argv[1] == 'preview' or not orphans:
    raise SystemExit(0)

backup_dir = base / 'backups'
backup_dir.mkdir(exist_ok=True)
backup_path = backup_dir / f'codex-catalog-before-alethe-cleanup-{datetime.now():%Y%m%d-%H%M%S}.sqlite'
backup = sqlite3.connect(backup_path)
catalog.backup(backup)
backup.close()
catalog.close()
print(f'Backup do catálogo: {backup_path}')

catalog = sqlite3.connect(catalog_path)
with catalog:
    for host_id, thread_id, _ in orphans:
        catalog.execute(
            "DELETE FROM local_thread_catalog WHERE host_id = ? AND thread_id = ? AND source_kind = 'vscode'",
            (host_id, thread_id),
        )
    catalog.execute('UPDATE local_thread_catalog_metadata SET catalog_revision = catalog_revision + 1 WHERE id = 1')
print(f'Entradas órfãs removidas: {len(orphans)}')
'@

$mode = if ($Preview) { 'preview' } else { 'clean' }
$catalogCode | python - $mode
if ($LASTEXITCODE -ne 0) {
    throw 'Falha ao reconciliar o catálogo da barra lateral.'
}

if (-not $Preview) {
    Write-Host "Limpeza concluída: $($sessions.Count) sessão(ões) apagada(s)."
}
