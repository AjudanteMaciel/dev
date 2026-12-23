---
name: repo-dev
description: Mapa de como funciona o repositório pessoal "dev" (Documents\dev) — estrutura de pastas, o workspace de configurações (sync.ps1, PowerToys, Windhawk, Terminal, VS Code, Linux), setup e restauração de PCs, ferramentas avulsas e o grafo de conhecimento do repo. Usar sempre que a pergunta ou tarefa envolver o repo dev, o workspace, onde fica alguma configuração, como sincronizar/aplicar configs ou como montar um PC novo.
---

# Repo dev

Repositório **público** de ambiente pessoal de desenvolvimento. Clone observado em `C:\Users\mdfaria\Documents\dev` (branch `main`); descubra o caminho real antes de agir. Não versiona senhas, tokens nem dados de trabalho.

## Mapa

| Pasta                                                      | O que é                                                                                                     | Versionado?                                |
| ---------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------- | ------------------------------------------ |
| `android/ docker/ go/ java/ node/ python/ react/ gamedev/` | Projetos e runtimes por tecnologia. `java/JVMS`, `node/nvm`, `python/pyenv` são os gerenciadores de versão. | Só `.gitkeep` e `desktop.ini`              |
| `projects/`                                                | Projetos pessoais, um por subpasta, cada um com o próprio repositório. Ícone em `workspace/icons/projects.ico`.| Só `.gitkeep` e `desktop.ini`              |
| `workspace/`                                               | Configurações do ambiente e o guia de setup (`workspace/AGENTS.md`). Coração do repo.                       | Sim                                        |
| `tools/`                                                   | Ferramentas avulsas (NotAFK, Everything, `umentor_query.txt`), descritas em `tools/README.md`.              | Parcial (`tools/Everything/` ignorada)     |
| `ia/`                                                      | Coisas de IA locais (SillyTavern, LLM local, Alethe). Guias em `ia/integracoes/`, servidores em `ia/mcps/`. Só `ia/skills/`, `ia/integracoes/` e `ia/Alethe/` entram no Git.         | Parcial                                    |
| `ia/skills/`                                               | Skills próprias, expostas aos agentes por junction (ver abaixo). Inclui esta.                               | Sim                                        |
| `work/`                                                    | Repositório **privado** e separado (skills de trabalho, repos, VPN). Ignorado aqui.                         | Não — nunca registrar nada dele neste repo |
| `icon_setup.bat`, `*/desktop.ini`                          | Aplica ícones às pastas a partir de `workspace/icons/<pasta>.ico`.                                          | Sim                                        |
| `install-pyenv-win.ps1`                                    | Instalador do pyenv-win dentro de `python/pyenv`.                                                           | Sim                                        |


## Workspace (`workspace/`)

- `sync.ps1` (Windows): espelha configs entre o sistema e o repo. Modos `Status`, `Pull` (sistema → repo), `Push` (repo → sistema) e `-InstallTask` (tarefa `DevWorkspaceConfigPull`, Pull a cada hora, sem commit). Cobre VS Code, Windows Terminal, perfil PowerShell + tema Oh My Posh, Winfetch e PowerToys.
- PowerToys: `windows/powertoys/` espelha `%LOCALAPPDATA%\Microsoft\PowerToys`, filtrado pela regex `$powerToysInclude` do `sync.ps1`. Caminhos do usuário viram `%LOCALAPPDATA%` no repo e são expandidos no Push. Estado de máquina (logs, históricos, `applied-layouts.json`) fica fora.
- Windhawk: `windows/windhawk/windhawk.ps1` (Status/Pull/Push) mantém `mods.json` (mods, ativação, settings lidos de `HKLM:\SOFTWARE\Windhawk\Engine\Mods`) e `mods/*.wh.cpp` (mods locais). Push exige admin.
- Wallpaper Engine: `windows/wallpaper-engine/` guarda a imagem e a máscara de contorno do wallpaper `ASCII-Ajustavel`. Fora do `sync.ps1`; aplicação manual descrita no `workspace/AGENTS.md`.
- `linux/sync.sh status|pull|push|--install-timer`: equivalente no Linux; só Ubuntu/WSL tem arquivos, Arch/NixOS/SteamOS são placeholders.
- `windows/setup-work.ps1 -Url <url>`: inicializa o repo privado em `work/` (init + pull) e cria as junctions de skills; `-SkillsOnly` só refaz as junctions.
- `vscode/`, `fonts/` (FiraCode Nerd Font), `icons/`, `docs/git_conventional_commits.txt` (referência de mensagens de commit).

## Fluxos principais

- **PC novo:** siga `workspace/AGENTS.md` de ponta a ponta — instalar ferramentas, depois `Push`. Nunca comece com `Pull` num PC recém-formatado.
- **PC desatualizado:** pause a tarefa horária, compare arquivo a arquivo, só então Push/Pull.
- **Nova configuração:** coloque na pasta do sistema certo, adicione o mapeamento no sincronizador e descreva o destino no `workspace/AGENTS.md`.
- **Skills:** cada subpasta de `work/skills/` e `ia/skills/` ganha junction com o mesmo nome em `~/.claude/skills/` e `~/.agents/skills/`. Não copie pastas.
- **Commits:** a tarefa horária altera arquivos sozinha; revise `git diff` (dados pessoais, caminhos absolutos) antes de commitar. Mensagens em português, estilo conventional commits com escopo (`feat(workspace): ...`).

## Grafo de conhecimento

`graphify-out/` (nesta pasta) tem o grafo do repo gerado pelo graphify: `graph.html` (rede navegável no navegador), `graph.json` e `GRAPH_REPORT.md` (comunidades, nós centrais, perguntas sugeridas). Para perguntas estruturais ("o que se liga a X", "qual o caminho entre A e B"):

```
graphify query "<pergunta>" --graph "<repo>/ia/skills/repo-dev/graphify-out/graph.json"
graphify path "sync.ps1" "PowerToys" --graph "<repo>/ia/skills/repo-dev/graphify-out/graph.json"
```

Para atualizar o grafo depois de mudanças, rode o graphify com `--update` a partir desta pasta. A raiz de varredura é a raiz do clone, gravada em `graphify-out/.graphify_root`; esse arquivo e `.graphify_python` são locais e não vão pro Git, então num PC novo recrie-os (caminho absoluto do clone e do Python do graphify) antes do update. As exclusões ficam em `graphify-out/.graphify_build.json`: fontes, ícones, `desktop.ini` e o código-fonte dos mods do Windhawk, que sozinho domina o grafo. O grafo pode estar defasado — em caso de dúvida, confira o arquivo real.
