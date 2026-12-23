# Restauração e atualização do ambiente de desenvolvimento

Este diretório é o guia para **restaurar o ambiente após uma formatação ou atualizar uma máquina que ficou desatualizada**. Quando eu disser "leia o AGENTS.md de `dev/workspace` e configure/atualize este PC", execute o fluxo completo para o sistema detectado. Não espere que eu copie manualmente as configurações ou repita cada etapa deste arquivo. Descubra o caminho real do clone e do meu diretório pessoal; os caminhos abaixo descrevem a instalação observada em 04/12/2026 e podem mudar.

Antes de formatar, siga [FORMATACAO.md](FORMATACAO.md): ele lista o que só existe no PC e a ordem de restauração.

## Instruções para o agente que fizer o setup

1. Identifique o sistema operacional e, no Linux, a distribuição por `/etc/os-release`. Leia este arquivo, o `README.md` da raiz e os arquivos de configuração relevantes antes de alterar o sistema. Confira o estado atual do Git e preserve mudanças minhas que já estiverem pendentes.
2. Faça um inventário do que já está instalado, das versões em uso, das variáveis de ambiente e dos destinos das configurações. Em uma máquina antiga, compare primeiro a cópia local do repositório com a origem remota e identifique diferenças locais ainda não registradas. Instale e configure o que faltar para reproduzir o ambiente descrito abaixo, seguindo a seção de Windows ou Linux. Confira instruções oficiais atuais das ferramentas antes de usar comandos de instalação, pois eles mudam com o tempo.
3. Em uma instalação nova, **aplique** os arquivos do repositório com `Push` depois de instalar os programas. Em uma máquina desatualizada, siga o fluxo de atualização abaixo antes de aplicar arquivos. `Pull` serve para trazer alterações feitas no sistema para o repositório; não o use como primeiro passo em um PC recém-formatado, pois pode substituir a configuração versionada por padrões novos.
4. Ajuste caminhos, `PATH` e variáveis para o clone e usuário atuais. Instale os ícones no Windows com `icon_setup.bat` a partir da raiz do repositório. Ative a sincronização periódica apenas depois de validar as configurações aplicadas.
5. Valide cada ferramenta, abra ou teste os programas quando possível e corrija falhas encontradas. Ao terminar, informe o que foi instalado, configurado, testado e o que depende de login, licença, senha, reinicialização ou decisão minha. Peça minha intervenção somente quando ela for realmente necessária.

Este repositório guarda apenas configurações pessoais sem senhas ou tokens. Antes de importar arquivos locais, revise o diff para evitar versionar segredos ou dados específicos da máquina. Não invente configurações ausentes nem trate uma pasta vazia como setup pronto.

## Fluxo para uma máquina desatualizada

1. Verifique o estado do clone local e obtenha a versão atual do repositório remoto sem descartar mudanças locais. Se houver conflitos, preserve ambas as versões e resolva o conteúdo antes de continuar.
2. Pause a sincronização periódica local durante a comparação. No Windows, a tarefa `DevWorkspaceConfigPull` importa arquivos desta máquina para o repositório a cada hora, sem abrir janela; no Linux, o timer faz o mesmo. Se ela continuar ativa, uma configuração antiga pode sobrescrever a versão recém-atualizada do repositório.
3. Compare por arquivo a configuração instalada na máquina, a versão antiga local e a versão atual do repositório. Preserve ajustes exclusivos desta máquina que ainda sejam desejados; remova caminhos obsoletos e dados pessoais antes de incorporá-los. Não execute `Pull` ou `Push` em lote enquanto houver divergências sem revisão.
4. Atualize ferramentas e versões necessárias conforme as configurações e os projetos em uso. Aplique os arquivos revisados com `Push`, ou copie apenas os arquivos escolhidos quando houver diferenças que não devem ser substituídas. Valide programas, comandos, variáveis de ambiente e aparência. Reative a sincronização periódica somente depois da validação.

## Organização

- `vscode/`, `icons/`, `fonts/`, `tools/` e `docs/`: recursos compartilhados. `docs/git_conventional_commits.txt` é uma referência de escrita, não uma configuração instalada.
- `windows/terminal/`: Windows Terminal, perfil PowerShell e tema Oh My Posh.
- `windows/winfetch/`: Winfetch e sua configuração.
- `windows/powertoys/`: configurações do PowerToys, espelhando `%LOCALAPPDATA%\Microsoft\PowerToys` (geral, cada módulo, layouts do FancyZones e plugins do PowerToys Run).
- `windows/wallpaper-engine/`: imagem (`user_image`) e máscara de contorno (`contour_mask`) usadas no meu wallpaper `ASCII-Ajustavel` do Wallpaper Engine. Não entram no `sync.ps1`; são aplicadas à mão (ver setup do Windows).
- `windows/windhawk/`: inventário do Windhawk. `mods.json` lista os mods, se estão ativos e as configurações de cada um; `mods/` guarda o código dos mods locais (feitos ou adaptados por mim); `windhawk.ps1` exporta e reaplica esse inventário.
- `../projects/`: projetos pessoais, um por subpasta e cada um com o próprio repositório Git. O conteúdo é ignorado por este repositório público; só `.gitkeep` e `desktop.ini` são versionados.
- `../tools/`: ferramentas avulsas, descritas em `tools/README.md` com o sistema a que cada uma se destina.
- `linux/ubuntu-wsl/`: arquivos Bash herdados do antigo `wls/`. Eles parecem vir de Ubuntu/WSL; confirme a distribuição antes de aplicá-los.
- `linux/arch/`, `linux/nixos/` e `linux/steamos/`: espaços reservados para configurações próprias dessas distribuições. Não reutilize arquivos de Ubuntu sem conferir compatibilidade. SteamOS ainda não tem configuração capturada.

## Windows

### Ferramentas usadas

| Finalidade                                              | Ferramenta e localização atual                                                                                           | Conferência após remontar o PC                                            |
|---------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------|
| Versões do Java                                         | JVMS em `dev/java/JVMS/jvms.exe`; JDK ativo exposto em `C:\Program Files\jdk` por `JAVA_HOME`                            | `jvms list`, `java -version`                                              |
| Versões do Node.js                                      | NVM for Windows em `dev/node/nvm/nvm.exe`; `NVM_HOME` aponta para essa pasta e `NVM_SYMLINK` para `dev/node/nodejs`      | `nvm list`, `node --version`, `npm --version`                             |
| Versões do Python                                       | pyenv-win em `dev/python/pyenv`; `PYENV_ROOT`, `PYENV_HOME` e `PYENV` apontam para essa instalação                       | `pyenv versions`, `python --version`                                      |
| Ambientes e pacotes Python                              | `uv` em `~/.local/bin/uv.exe`                                                                                            | `uv --version`                                                            |
| Pacotes de sistema                                      | Chocolatey e WinGet                                                                                                      | `choco list --limit-output`, `winget list`                                |
| Utilitários do Windows (FancyZones, PowerToys Run etc.) | PowerToys instalado por usuário via WinGet em `%LOCALAPPDATA%\PowerToys`                                                 | `winget list --id Microsoft.PowerToys -e`                                 |
| Build Android/Java                                      | Android SDK em `%LOCALAPPDATA%\Android\Sdk`; Gradle instalado pelo Chocolatey                                            | `adb version`, `gradle --version`                                         |
| Busca instantânea de arquivos e tamanhos de pastas      | Everything 1.5 (voidtools), versão portátil em `dev/tools/Everything`, com o serviço `Everything` e início com o Windows | `Get-Service Everything`, pesquisar um arquivo na janela do Everything    |
| Mods do Windows (taskbar, menu Iniciar, Explorer)       | Windhawk instalado via WinGet; mods e configurações em `workspace/windows/windhawk`                                      | `winget list --id RamenSoftware.Windhawk -e`, `windhawk.ps1 -Mode Status` |

JVMS, NVM e pyenv-win são gerenciadores de versões; `uv` gerencia ambientes e dependências Python. Chocolatey e WinGet instalam ferramentas no sistema. A lista descreve o estado observado neste PC, não versões obrigatórias para todos os projetos.

### Ordem de setup

1. Instale Git, PowerShell 7, VS Code, Windows Terminal, Oh My Posh e Winfetch conforme o uso. Clone o repositório antes de configurar os gerenciadores cujos executáveis ficam dentro de `dev/`.
2. Configure JVMS para que `jvms` esteja no `PATH`. Execute `jvms list` e, se necessário, `jvms init` para preparar o destino de `JAVA_HOME`. O próprio `jvms init` orienta limpar referências antigas a Java de `JAVA_HOME` e `PATH` antes da inicialização. Selecione uma instalação com `jvms switch <versão>`; confirme com `java -version`.
3. Configure NVM for Windows com `NVM_HOME` apontando para `node/nvm` e `NVM_SYMLINK` para `node/nodejs` no clone atual. Ajuste `root` e `path` em `node/nvm/settings.txt`, que hoje contêm caminhos absolutos desta máquina. Coloque NVM e o symlink no `PATH`. Use `nvm list` e `nvm use <versão>`; confirme com `node --version`.
4. Instale pyenv-win em `python/pyenv` dentro do clone atual, seguindo o mesmo padrão de JVMS e NVM. Configure `PYENV`, `PYENV_HOME` e `PYENV_ROOT` para essa pasta e inclua `python/pyenv/bin` e `python/pyenv/shims` no `PATH`. Depois use `pyenv versions` e `pyenv global <versão>`. A instalação local e as versões de Python são ignoradas pelo Git, então devem ser instaladas novamente em outro PC. Instale `uv` separadamente se quiser o mesmo fluxo Python deste PC; confirme ambos com os comandos da tabela.
5. Instale o Android SDK e defina `ANDROID_HOME` e `ANDROID_SDK_ROOT` para o diretório real do SDK. Gradle foi encontrado pelo Chocolatey; confira a versão exigida por cada projeto antes de instalar ou atualizar.
6. Instale o PowerToys com `winget install --id Microsoft.PowerToys -e --source winget --scope user` e abra-o uma vez para criar a pasta de configuração. Feche-o pela bandeja antes do `Push`, pois ele regrava as configurações ao sair; o script avisa se ele ainda estiver aberto. O `Push` aplica os módulos ativados (`settings.json` da raiz), as configurações de cada módulo, o mapeamento do Keyboard Manager, os plugins do PowerToys Run e os layouts do FancyZones. Depois dele, abra o PowerToys, confira os módulos e, no editor do FancyZones (`Win+Shift+'`), aplique `Layout personalizado 1` no monitor ultrawide (o layout foi desenhado para uma área de 3440x1392).
   O sincronizador grava `%LOCALAPPDATA%` no lugar do caminho do usuário e o expande no `Push`. Ficam de fora, por serem estado da máquina ou histórico: logs, `Updates/`, `UpdateState.json`, `last_version_run.json`, `oobe_settings.json`, `settings-placement.json`, `settings-telemetry.json`, o histórico do Color Picker, as listas recentes do PowerRename, o histórico, o cache e as seleções do PowerToys Run e, no FancyZones, `applied-layouts.json` (traz identificadores e números de série dos monitores), `app-zone-history.json`, `editor-parameters.json` e `last-used-virtual-desktop.json`. Para versionar outro arquivo do PowerToys, inclua-o em `$powerToysInclude` no `sync.ps1`. O `Pull` e o `Status` também ignoram um arquivo quando só mudaram campos que o PowerToys regrava sozinho (`ActivateTimes`, `WindowLeft`, `WindowTop`, `LastIndexTime` e as descrições dos plugins); quando há outra mudança, o arquivo é importado inteiro. A lista fica em `$powerToysVolatile`.
7. Instale o Everything 1.5 portátil em `dev/tools/Everything`, pasta ignorada pelo Git. Baixe o zip x64 portátil da versão 1.5 pela página oficial da voidtools (o 1.5 fica no tópico de downloads do fórum; a versão observada neste PC é 1.5.0.1425b) e extraia-o nessa pasta. Não use o instalador nem o pacote do WinGet: eles instalam em `Program Files`. Abra o `Everything.exe`, e em **Ferramentas > Opções**:
   - em **Geral**, ative o **Serviço do Everything** (indexa NTFS sem pedir administrador) e **Iniciar com o Windows**;
   - em **Índices**, ative **Indexar tamanho do arquivo** e **Indexar tamanho da pasta**; o mod *Better file sizes in Explorer details* do Windhawk depende disso para mostrar o tamanho das pastas;
   - mantenha a instância sem nome (`instance_name` vazio no `Everything.ini`), que é a que o mod procura.
   Confirme com `Get-Service Everything` (em execução, início automático) e com uma pesquisa na janela do Everything.
8. Instale o Windhawk com `winget install --id RamenSoftware.Windhawk -e --source winget`. Em seguida:
   - instale pelo catálogo do Windhawk cada mod de `windhawk/mods.json` que não comece com `local@`;
   - para cada mod local (`local@...`), clique em **Create a New Mod**, cole o arquivo correspondente de `windhawk/mods/`, compile com Ctrl+B e saia do editor;
   - num PowerShell como administrador, execute `pwsh -NoProfile -File .\workspace\windows\windhawk\windhawk.ps1 -Mode Push` a partir da raiz do repositório. Ele grava as configurações salvas e ativa ou desativa cada mod como no inventário; mods ainda não instalados são apontados e pulados;
   - desative e reative os mods (ou reinicie o Windhawk) para que releiam as configurações, e confira com `-Mode Status`.
   `windows-11-file-explorer-styler-blurfix` é uma versão adaptada do *Windows 11 File Explorer Styler*: tinta configurável no blur, glifos claros nos botões da janela, painel lateral escurecido e alfinetes afastados da borda. Mantenha o mod original do catálogo desativado ou desinstalado, pois os dois mexem no Explorer. Ele não recebe as atualizações do original.
   Para trazer mudanças feitas no Windhawk para o repositório, execute `windhawk.ps1 -Mode Pull` (não precisa de administrador) e revise o `git diff`. Mods com `-debug` no nome não entram no inventário.
9. Para o Wallpaper Engine (Steam), copie as imagens de `windows/wallpaper-engine/` para `~/Pictures`. Abra o wallpaper `ASCII-Ajustavel` (projeto local em `wallpaper_engine/projects/myprojects/`) e, nas propriedades, selecione `Retrato Encantado com Fumaça e Ouro.png` como imagem (`user_image`) e `Retrato Neon de Contorno Monocromático.png` como máscara de contorno (`contour_mask`). O Wallpaper Engine guarda esses caminhos em `config.json`, dentro da pasta de instalação; se as imagens estiverem em outro lugar, selecione-as de novo pela interface.
10. Sincronize as configurações pessoais pelos comandos abaixo. A sincronização não instala os programas nem configura `PATH` ou variáveis de ambiente.

### Configurações versionadas

1. Execute `pwsh -NoProfile -File .\workspace\sync.ps1 -Mode Status` a partir da raiz do repositório para ver diferenças.
2. Execute `pwsh -NoProfile -File .\workspace\sync.ps1 -Mode Pull` para trazer as configurações locais ao repositório. Revise `git diff` antes de registrar.
3. Execute `pwsh -NoProfile -File .\workspace\sync.ps1 -Mode Push` em uma instalação nova para aplicar os arquivos versionados. O tema Oh My Posh é instalado em `~/.config/oh-my-posh/`, onde o perfil PowerShell o procura.
4. Para importar alterações locais a cada hora sem abrir uma janela, execute `pwsh -NoProfile -File .\workspace\sync.ps1 -InstallTask`. Isso cria a tarefa de usuário `DevWorkspaceConfigPull`. Para removê-la, use `Unregister-ScheduledTask -TaskName DevWorkspaceConfigPull -Confirm:$false`.

O agendamento importa a máquina para o repositório; ele não cria commits e não envia nada ao Git remoto. Revise diferenças e informações pessoais antes de publicar. Feche os aplicativos antes de usar `Push` para evitar que eles sobrescrevam a configuração aplicada.

## Linux

Ao receber o mesmo pedido após instalar Linux, identifique a distribuição e conduza o setup de ponta a ponta: instale ferramentas compatíveis, configure shell, editor, fontes e gerenciadores de versões, aplique os arquivos versionados e valide cada componente. Use o gerenciador de pacotes e o modelo de configuração próprios da distribuição. No NixOS, integre mudanças à configuração declarativa existente; no SteamOS, confira as limitações de atualização e persistência antes de alterar o sistema. Não suponha que comandos de Windows funcionam no Linux.

Use `bash workspace/linux/sync.sh status|pull|push`. O script detecta Arch, NixOS, SteamOS e Ubuntu via `/etc/os-release`, sincroniza o VS Code compartilhado e aplica `.bashrc`/`.profile` apenas em Ubuntu/WSL. As pastas `arch/`, `nixos/` e `steamos/` ainda são pontos de partida, **não setups completos**. Quando uma dessas distribuições estiver instalada, levante as configurações reais, crie arquivos próprios na pasta correspondente e amplie o script de sincronização. Para importar automaticamente a cada hora, execute `bash workspace/linux/sync.sh --install-timer` em uma sessão com systemd de usuário, após validar o fluxo. Para remover o timer, use `systemctl --user disable --now dev-workspace-sync.timer`.

## Agentes de IA

1. Instale o Codex e o Claude Code conforme as instruções oficiais atuais. Confirme com `codex --version` e `claude --version`.
2. A pasta `work/` é ignorada por este repositório público. Pergunte se tenho um repositório privado de trabalho. Se tiver, inicialize-o dentro de `work/` com `git init`, `git remote add origin <URL que eu informar>` e `git pull origin main`. Use `init` + `pull`, e não `clone`, porque a pasta já existe e não está vazia. Nunca registre a URL, o nome da empresa ou detalhes do trabalho neste repositório.
3. Exponha as skills aos agentes com junctions (Windows: `New-Item -ItemType Junction`; Linux: `ln -s`). Para cada subpasta de `work/skills/` e, se existir, de `ia/skills/`, crie um link com o mesmo nome em `~/.agents/skills/`, que o Codex lê, e em `~/.claude/skills/`, que o Claude Code lê. Não copie as pastas: os links mantêm uma única fonte versionada.
   No Windows, os passos 2 e 3 são feitos por `pwsh -NoProfile -File .\workspace\windows\setup-work.ps1 -Url <URL>`. O script para sem sobrescrever nada se algum arquivo versionado já existir em `work/`. Com `-SkillsOnly`, ele só recria as junctions.
4. Checklist manual, que depende de mim:
   - fazer login no Codex, no Claude Code e nas contas Git usadas;
   - configurar a VPN com os arquivos de `work/config/`, que não são versionados;
   - clonar os repositórios de trabalho em `work/repos/`.

## Projetos pessoais

1. Antes de formatar, confira cada subpasta de `projects/`: o que não tiver repositório remoto atualizado existe só nesta máquina e precisa de backup. Este repositório não guarda nada delas.
2. No PC novo, a pasta vem do clone com o ícone. Pergunte quais projetos quero restaurar e clone cada um em `projects/<nome>`. Os que não tiverem remoto voltam pelo backup.
3. Não registre aqui nomes, URLs nem detalhes de projetos privados.

## Manutenção

Ao adicionar uma configuração, coloque-a na pasta do sistema ou distribuição adequada, acrescente um mapeamento ao sincronizador e descreva o destino aqui. Evite caminhos absolutos e arquivos com credenciais. `workspace_setup.txt` foi removido; este arquivo descreve o fluxo atual.
