# Graph Report - dev  (2026-12-06)

## Corpus Check
- Corpus is ~18,529 words - fits in a single context window. You may not need a graph.

## Summary
- 148 nodes · 167 edges · 14 communities (9 shown, 5 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 11 edges (avg confidence: 0.85)
- Token cost: 63,631 input · 0 output

## Community Hubs (Navigation)
- Winfetch (info do sistema)
- Windows Terminal
- Tema Oh My Posh
- Repo dev, ícones e work
- Sincronização de configs
- Ferramentas e convenções
- NotAFK (código C#)
- Apps Windows (PowerToys, Everything, Windhawk)
- Instalador pyenv-win
- Config do Winfetch
- Gerenciadores de versão
- Projeto NotAFK (.csproj)

## God Nodes (most connected - your core abstractions)
1. `Program` - 6 edges
2. `get_level_info()` - 6 edges
3. `AGENTS.md - Restauracao e atualizacao do ambiente` - 6 edges
4. `Workspace de Desenvolvimento (dev repo)` - 5 edges
5. `Push / Pull sync modes` - 5 edges
6. `Main()` - 4 edges
7. `transient_prompt` - 4 edges
8. `secondary_prompt` - 4 edges
9. `Ferramentas (tools catalog)` - 4 edges
10. `uMentor transcript extractor (async IIFE)` - 4 edges

## Surprising Connections (you probably didn't know these)
- `Workspace de Desenvolvimento (dev repo)` --references--> `AGENTS.md - Restauracao e atualizacao do ambiente`  [EXTRACTED]
  README.md → workspace/AGENTS.md
- `work/ private repo (init + pull)` --references--> `Estrutura de Pastas (android, docker, go, java, node, python, react, work, workspace)`  [INFERRED]
  workspace/AGENTS.md → README.md
- `Instrucoes para o agente que fizer o setup` --references--> `icon_setup.bat`  [EXTRACTED]
  workspace/AGENTS.md → README.md
- `NotAFK` --conceptually_related_to--> `AGENTS.md - Restauracao e atualizacao do ambiente`  [INFERRED]
  tools/NotAFK/README.md → workspace/AGENTS.md
- `Ferramentas (tools catalog)` --references--> `AGENTS.md - Restauracao e atualizacao do ambiente`  [EXTRACTED]
  tools/README.md → workspace/AGENTS.md

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Windows language version managers kept inside dev/ clone** — workspace_agents_jvms, workspace_agents_nvm_windows, workspace_agents_pyenv_win [EXTRACTED 1.00]
- **Periodic machine-to-repo config sync** — workspace_sync, workspace_linux_sync, workspace_agents_devworkspaceconfigpull, workspace_agents_dev_workspace_sync_timer, workspace_agents_push_pull [EXTRACTED 1.00]
- **Everything folder-size indexing feeding Windhawk Explorer mod** — tools_readme_everything, workspace_agents_everything_setup, workspace_agents_better_file_sizes_mod, workspace_agents_windhawk [EXTRACTED 1.00]

## Communities (14 total, 5 thin omitted)

### Community 0 - "Winfetch (info do sistema)"
Cohesion: 0.08
Nodes (7): get_level_info(), get_percent_bar(), info_battery(), info_cpu_usage(), info_disk(), info_memory(), to_units()

### Community 1 - "Windows Terminal"
Cohesion: 0.10
Nodes (19): actions, centerOnLaunch, copyFormatting, copyOnSelect, defaultProfile, firstWindowPreference, $help, initialCols (+11 more)

### Community 2 - "Tema Oh My Posh"
Cohesion: 0.14
Nodes (13): blocks, console_title_template, osc99, $schema, secondary_prompt, background, foreground, template (+5 more)

### Community 3 - "Repo dev, ícones e work"
Cohesion: 0.19
Nodes (9): desktop.ini folder icons, Workspace de Desenvolvimento (dev repo), Estrutura de Pastas (android, docker, go, java, node, python, react, work, workspace), icon_setup.bat, scripts/ environment setup scripts, Agentes de IA (Codex, Claude Code), work/ private repo (init + pull), Initialize-WorkRepo() (+1 more)

### Community 4 - "Sincronização de configs"
Cohesion: 0.19
Nodes (7): dev-workspace-sync.timer (systemd user), DevWorkspaceConfigPull scheduled task, Linux configs (ubuntu-wsl, arch, nixos, steamos), Push / Pull sync modes, Windows Terminal, PowerShell profile, Oh My Posh, Winfetch, sync.sh script, sync_file()

### Community 5 - "Ferramentas e convenções"
Cohesion: 0.18
Nodes (11): C# .NET 9 WinExe single-file x64 publish, NotAFK, Ferramentas (tools catalog), umentor_query.txt tool entry, capturar(), Clipboard copy with DevTools copy() fallback, falas Map (cue id -> tempo, texto), uMentor transcript extractor (async IIFE) (+3 more)

### Community 7 - "Apps Windows (PowerToys, Everything, Windhawk)"
Cohesion: 0.29
Nodes (8): Everything 1.5 (voidtools, portable), Android SDK and Gradle, Better file sizes in Explorer details (Windhawk mod), Chocolatey and WinGet, Everything 1.5 setup step, windows-11-file-explorer-styler-blurfix (local mod), PowerToys (FancyZones, PowerToys Run, Keyboard Manager), Windhawk (mods.json, windhawk.ps1)

### Community 8 - "Instalador pyenv-win"
Cohesion: 0.60
Nodes (5): Get-CurrentVersion(), Get-LatestVersion(), Main(), Remove-PyEnv(), Remove-PyEnvVars()

### Community 11 - "Gerenciadores de versão"
Cohesion: 0.50
Nodes (4): JVMS (Java version manager), NVM for Windows, pyenv-win, uv (Python envs and packages)

## Knowledge Gaps
- **14 isolated node(s):** `net9.0`, `Microsoft.NET.Sdk`, `scripts/ environment setup scripts`, `C# .NET 9 WinExe single-file x64 publish`, `falas Map (cue id -> tempo, texto)` (+9 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 82 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **5 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `AGENTS.md - Restauracao e atualizacao do ambiente` connect `Ferramentas e convenções` to `Repo dev, ícones e work`, `Sincronização de configs`?**
  _High betweenness centrality (0.037) - this node is a cross-community bridge._
- **What connects `net9.0`, `Microsoft.NET.Sdk`, `scripts/ environment setup scripts` to the rest of the system?**
  _14 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Winfetch (info do sistema)` be split into smaller, more focused modules?**
  _Cohesion score 0.07741935483870968 - nodes in this community are weakly interconnected._
- **Why does `Push / Pull sync modes` connect `Sincronização de configs` to `Repo dev, ícones e work`, `Apps Windows (PowerToys, Everything, Windhawk)`?**
  _High betweenness centrality (0.037) - this node is a cross-community bridge._
- **Should `Windows Terminal` be split into smaller, more focused modules?**
  _Cohesion score 0.1 - nodes in this community are weakly interconnected._
- **Why does `Ferramentas (tools catalog)` connect `Ferramentas e convenções` to `Apps Windows (PowerToys, Everything, Windhawk)`?**
  _High betweenness centrality (0.026) - this node is a cross-community bridge._
- **Should `Tema Oh My Posh` be split into smaller, more focused modules?**
  _Cohesion score 0.14285714285714285 - nodes in this community are weakly interconnected._