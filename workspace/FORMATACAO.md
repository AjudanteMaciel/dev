# Antes e depois de formatar um PC

O Git guarda configurações, skills e guias. Este documento cobre o resto: o que **só existe na máquina** e se perde na formatação. Serve para qualquer PC, usuário ou pasta. A instalação das ferramentas está em [AGENTS.md](AGENTS.md).

Convenções: `<dev>` é a raiz deste repositório, onde quer que esteja clonado, e `~` é a pasta do usuário. Rodar os comandos a partir de `<dev>`. Itens que não existirem na máquina são ignorados.

> **Regra para agentes:** os chats do SillyTavern são proibidos. Não abrir, listar, pesquisar, copiar nem conferir nada em `ia/SillyTavern/`. O backup dessa pasta sou eu quem faço, à mão.

A parte de trabalho está em `work/FORMATACAO.md`, no repositório privado, quando ele existir na máquina.

## 1. Escolher o destino

Usar disco externo ou nuvem. Outra partição do mesmo disco **não é backup**: some junto se o disco for apagado ou falhar. Para saber em que disco físico cada unidade está:

| Sistema | Comando |
| --- | --- |
| Windows (administrador, se pedir) | `Get-Partition \| Where-Object DriveLetter \| Select-Object DriveLetter, DiskNumber` |
| Linux | `lsblk -o NAME,TYPE,SIZE,MOUNTPOINT` |
| macOS | `diskutil list` |

O backup terá chaves, sessões e senhas: usar disco criptografado ou arquivo com senha, e nunca um repositório Git.

## 2. Descobrir o que só existe na máquina

**Arquivos que o Git ignora** (Git Bash no Windows):

```bash
git ls-files --others --ignored --exclude-standard --directory | grep -v '^ia/SillyTavern'
```

Tudo o que aparecer e não puder ser baixado de novo precisa de backup.

**Repositórios com trabalho não enviado:**

```bash
find . -maxdepth 6 \( -name node_modules -o -name nvm -o -name pyenv -o -name JVMS -o -name .venv -o -name SillyTavern \) -prune -o -name .git -print | while read -r g; do
  r=$(dirname "$g")
  a=$(git -C "$r" status -s | wc -l); s=$(git -C "$r" stash list | wc -l)
  n=$(git -C "$r" log --branches --not --remotes --oneline | wc -l); m=$(git -C "$r" remote | head -1)
  if [ "$((a + s + n))" -gt 0 ] || [ -z "$m" ]; then
    echo "$r | alterados=$((a)) stash=$((s)) nao_enviados=$((n)) remoto=${m:-NENHUM}"
  fi
done
```

Só aparecem os que têm pendência. **Stash e branch local não vão no push**: criar uma branch ou copiar a pasta inteira, com `.git`. Repetir nas outras pastas onde houver repositórios.

## 3. Copiar

Fechar antes os agentes, o Alethe e os servidores locais de `ia/mcps/`, para não copiar bancos de dados em uso. Cada servidor tem o seu comando de parar no [guia da integração](../ia/integracoes/README.md); projetos com quadro próprio do Excalidraw têm o atalho de fechar na pasta deles.

### O que copiar

| O que | Onde |
| --- | --- |
| Documentos pessoais (sensível) | `<dev>/docs` |
| Projetos pessoais e jogos | `<dev>/projects`, `<dev>/gamedev` |
| Dados dos MCPs e das integrações | `<dev>/ia/mcps`, `<dev>/ia/integracoes/*.local.md` |
| Trabalho | `<dev>/work` |
| Chaves e configuração do Git (sensível) | `~/.ssh`, `~/.gitconfig` |
| Claude Code (sensível: o `.claude.json` tem URLs privadas) | `~/.claude.json`, `~/.claude/settings.json`, `~/.claude/CLAUDE.md`, `~/.claude/projects` |
| Codex (sensível) | `~/.codex/config.toml`, `~/.codex/skills`, `~/.codex/sessions` |
| Alethe (Windows) | `Alethe` e `com.kc1t.alethe`, em `%APPDATA%` e `%LOCALAPPDATA%` |
| SillyTavern | `<dev>/ia/SillyTavern`. **Só eu copio, à mão** |

### Windows (PowerShell)

Trocar só o `$dest`. O `/XJ` é obrigatório: sem ele, a cópia segue os atalhos das skills e duplica pastas.

```powershell
$dest = 'E:\backup-pc'
$dev = (git rev-parse --show-toplevel) -replace '/', '\'
$pastas = [ordered]@{
    'dev\docs' = "$dev\docs"; 'dev\projects' = "$dev\projects"; 'dev\gamedev' = "$dev\gamedev"
    'dev\ia\mcps' = "$dev\ia\mcps"; 'dev\ia\integracoes' = "$dev\ia\integracoes"; 'dev\work' = "$dev\work"
    'home\.ssh' = "$HOME\.ssh"; 'home\.claude\projects' = "$HOME\.claude\projects"
    'home\.codex\skills' = "$HOME\.codex\skills"; 'home\.codex\sessions' = "$HOME\.codex\sessions"
    'roaming\Alethe' = "$env:APPDATA\Alethe"; 'local\Alethe' = "$env:LOCALAPPDATA\Alethe"
    'roaming\com.kc1t.alethe' = "$env:APPDATA\com.kc1t.alethe"; 'local\com.kc1t.alethe' = "$env:LOCALAPPDATA\com.kc1t.alethe"
}
foreach ($p in $pastas.GetEnumerator()) {
    if (-not (Test-Path $p.Value)) { "nao existe: $($p.Value)"; continue }
    robocopy $p.Value (Join-Path $dest $p.Key) /E /XJ /R:1 /W:1 /XD node_modules .venv __pycache__ /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { Write-Warning "FALHOU: $($p.Value)" } else { "ok: $($p.Key)" }
}
foreach ($a in '.gitconfig', '.claude.json', '.claude\settings.json', '.claude\CLAUDE.md', '.codex\config.toml') {
    if (-not (Test-Path "$HOME\$a")) { continue }
    $alvo = Join-Path $dest "home\$a"
    New-Item -ItemType Directory -Force (Split-Path $alvo) | Out-Null
    Copy-Item "$HOME\$a" $alvo -ErrorAction Continue
}
```

### Linux e macOS (Bash)

```bash
dest=/caminho/do/disco/backup-pc
dev=$(git rev-parse --show-toplevel)
copiar() { # base, nome no backup, itens relativos à base
  base=$1; nome=$2; shift 2
  mkdir -p "$dest/$nome"
  for i in "$@"; do
    if [ ! -e "$base/$i" ]; then echo "nao existe: $base/$i"; continue; fi
    if (set -o pipefail; tar -C "$base" --exclude=node_modules --exclude=.venv --exclude=__pycache__ -cf - "$i" | tar -C "$dest/$nome" -xf -); then
      echo "ok: $nome/$i"
    else
      echo "FALHOU: $base/$i"
    fi
  done
}
copiar "$dev" dev docs projects gamedev ia/mcps ia/integracoes work
copiar "$HOME" home .ssh .gitconfig .claude.json .claude/settings.json .claude/CLAUDE.md .claude/projects .codex/config.toml .codex/skills .codex/sessions
```

O backup fica em `dev/`, `home/` e, no Windows, `roaming/` e `local/`, sem o nome do usuário. Assim ele serve em outro PC. Os comandos não copiam o SillyTavern de propósito.

### Conferir e decidir

- Tudo o que o passo 2 listou e não está na tabela.
- Área de Trabalho, Downloads, Documentos, Imagens e Vídeos; pastas de outros apps de IA; códigos de backup de contas em arquivos soltos.
- Saves de jogos sem nuvem e configurações de apps (cliente de banco, OBS, áudio, Postman).
- Distribuições do WSL (`wsl -l -v` e `wsl --export <distro> <arquivo>.tar`) e volumes do Docker com dados.
- Modelos de IA locais: são grandes e podem ser baixados de novo; copiar só o que foi feito por mim.
- Senhas dos navegadores: confirmar a sincronização da conta.

Não precisa copiar o que é reinstalado: `node_modules`, `.venv`, caches e os gerenciadores de versão em `node/`, `java/` e `python/`.

## 4. Conferir antes de apagar

- [ ] Nenhum "FALHOU" na cópia, e todo "nao existe" era esperado.
- [ ] Alguns arquivos abrem **a partir do backup**: um documento, um projeto e um quadro do Excalidraw.
- [ ] Passo 2 repetido, sem pendências que não estejam no backup.
- [ ] SillyTavern copiado por mim, se existir.
- [ ] `work/FORMATACAO.md` conferido, se existir.
- [ ] Acesso às contas sem depender deste PC, com o segundo fator em outro aparelho.
- [ ] Senhas do cofre do sistema (Gerenciador de Credenciais, Chaves ou keyring) guardadas em um gerenciador de senhas. Elas não vêm na cópia de arquivos.
- [ ] Disco de backup desconectado antes de formatar.

## 5. Restaurar

1. Instalar o Git, devolver `~/.ssh` e clonar este repositório. No Linux e no macOS, corrigir as permissões: `chmod 700 ~/.ssh && chmod 600 ~/.ssh/id_*`. Sem a chave antiga, criar outra e cadastrar no GitHub.
2. Pedir ao agente: "leia o `AGENTS.md` de `dev/workspace` e configure este PC". Em instalação nova, usar `Push`, nunca `Pull`.
3. Recriar o `work/` a partir do remoto e só depois devolver os arquivos que o Git não guarda.
4. Devolver `docs/`, `projects/`, `gamedev/`, `ia/mcps/` e os `*.local.md`, sem sobrescrever arquivos versionados com cópias antigas.
5. Com os apps fechados, devolver as conversas, as skills do Codex e os dados do Alethe. Usar `.claude.json`, `settings.json` e `config.toml` antigos como referência, sem copiá-los por cima dos novos.
6. Recriar os atalhos das skills. No Windows, com o PowerShell 7: `pwsh -NoProfile -File ./workspace/windows/setup-work.ps1 -SkillsOnly`. No Linux e no macOS, com `ln -s`, conforme o [AGENTS.md](AGENTS.md).
7. Reinstalar os MCPs pelos [guias das integrações](../ia/integracoes/README.md), **trocando os caminhos dos exemplos pelos deste PC**. Recriar os ambientes (`uv sync`, `npm install`) em vez de copiá-los; programas compilados precisam ser recompilados se o sistema mudar. Nunca deixar a mesma sessão do WhatsApp rodando em dois PCs.
8. Se o usuário ou a pasta do clone mudou, procurar o caminho antigo nas configurações: `.mcp.json` e `.codex/config.toml` dos projetos, `~/.claude.json` e `~/.codex/config.toml`. O Claude Code separa conversas e memória por caminho: em `~/.claude/projects`, a pasta do projeto precisa ter o nome correspondente ao caminho novo.
9. Eu devolvo o SillyTavern.
10. Fazer login nos apps e recadastrar as senhas do cofre do sistema.

## 6. Testar

- [ ] `git pull` funciona nos repositórios.
- [ ] `claude mcp list` e `codex mcp list` mostram os servidores.
- [ ] Uma sessão nova de cada agente lista as skills.
- [ ] Os quadros do Excalidraw abrem com os desenhos.
- [ ] As integrações em uso respondem ao teste do seu guia.

Guardar o backup por algumas semanas antes de apagar.

## Manutenção

Ao criar algo que só exista na máquina, conferir se o passo 2 o encontra e se a tabela o cobre. Não registrar aqui dados de um PC específico; detalhes privados vão em `work/FORMATACAO.md` ou em um `.local.md`.
