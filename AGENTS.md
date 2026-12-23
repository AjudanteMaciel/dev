# Manual do workspace dev

Regras que valem para todas as pastas de `dev`. Cada projeto pode ter o próprio `AGENTS.md` com regras mais específicas, como [work/AGENTS.md](work/AGENTS.md) e [workspace/AGENTS.md](workspace/AGENTS.md).

## Atalhos

Em qualquer pasta de `dev`, para aprovar PRs de trabalho ou reagir no Teams, consulte [work/AGENTS.md](work/AGENTS.md) e siga a skill indicada ali, inclusive se o agente não descobrir skills automaticamente. Use o MCP de cada serviço primeiro. Se faltar a operação, avise e prefira integração direta autorizada. Não abra nem controle a interface do PC nesse fluxo sem pedido explícito.

Em qualquer pasta de `dev`, quando eu pedir `/cp`,`$cp` ou simplesmente cp, siga a [skill cp](ia/skills/cp/SKILL.md) para copiar o trecho relevante da conversa para a área de transferência. Se eu indicar um trecho, dê preferência a ele.

## Pastas

- `docs/`: meus documentos pessoais (MEI, NFS-e e outros). Fora do Git pelo `.gitignore` da própria pasta; nada dela vai para o remoto.
- `ia/integracoes/`: guias das [integrações pessoais](ia/integracoes/README.md) (WhatsApp, Excalidraw, Google Agenda, MacroDroid, Notion). As de trabalho ficam em `work/integracoes/`.
- `workspace/FORMATACAO.md`: o que salvar [antes de formatar o PC](workspace/FORMATACAO.md) e como restaurar.
- Demais pastas: ver o [README](README.md).

## Regras

1. Responder em português.
2. `docs/` é sensível: não ler, exibir nem copiar seu conteúdo sem eu pedir. Exceção: o arquivo da tarefa que eu pedir, como `docs/mei.md` ao pagar o MEI ou emitir NFS-e.
3. Dados de `docs/` (CNPJ, CPF, senhas) não vão para commits, mensagens, logs nem outros arquivos; usar só na tarefa e no site oficial dela.
4. Os chats do SillyTavern são **proibidos para todos os agentes**, inclusive subagentes: não abrir, listar, pesquisar, copiar nem resumir nada em `ia/SillyTavern/`. Excluir essa pasta de buscas e varreduras em `ia/`.
5. Não emitir, pagar nem enviar nada em sistemas externos sem meu OK explícito.
6. Preservar os arquivos `.gitkeep` e `desktop.ini` de organização das pastas.
7. Antes de começar um projeto novo (mod, ferramenta, app, script público), fazer uma boa busca por algo que já resolva o mesmo problema: repositórios oficiais e catálogos do ecossistema (ex.: windhawk-mods), opções e configurações de ferramentas que já uso, GitHub e web. Mostrar o que encontrei e seguir só com meu OK. Se já existir, preferir usar ou contribuir com o existente. Motivo: o mod `taskbar-dock-click-through` saiu redundante com a opção *Click-through taskbar* do Windows 11 Taskbar Styler e o PR foi abandonado.
