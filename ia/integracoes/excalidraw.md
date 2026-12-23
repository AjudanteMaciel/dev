# Quadro local do Excalidraw

Use o servidor MCP `excalidraw` para brainstorms e diagramas desenhados em conjunto. O quadro roda localmente em http://127.0.0.1:3000 e sincroniza em tempo real: o agente cria e lê elementos pelo MCP e o usuário edita no navegador. O pacote é o [mcp-excalidraw-server](https://github.com/yctimlin/mcp_excalidraw), de código aberto (MIT).

## Instalação

O MCP fica no escopo do usuário, em `~/.claude.json`, e vale para qualquer pasta. Requer Node 20 ou superior.

```
claude mcp add excalidraw --scope user -e EXPRESS_SERVER_URL=http://127.0.0.1:3000 -e ENABLE_CANVAS_SYNC=true -e "EXCALIDRAW_DATA_DIR=C:\Users\mdfaria\Documents\dev\ia\mcps\excalidraw\dados" -- npx -y mcp-excalidraw-server
```

Depois de instalar, reconecte pelo `/mcp`. Se o servidor não aparecer, reinicie com `claude --continue`. O `/clear` não recarrega os servidores MCP.

## Quadro e persistência

- O MCP sobe o servidor do quadro sozinho quando precisa. Para abrir uma sessão à mão, use `dev\ia\mcps\excalidraw\Iniciar-Excalidraw.bat`: ele sobe o quadro com a persistência, ou reaproveita o que já estiver rodando, e abre no navegador padrão. Para encerrar, use `dev\ia\mcps\excalidraw\Fechar-Excalidraw.bat`. Pelo terminal, os equivalentes são `npx -y mcp-excalidraw-server start` e `npx -y mcp-excalidraw-server stop`. O `start` roda em segundo plano e devolve o PID.
- O estado fica em `dev\ia\mcps\excalidraw\dados` (`canvas-state-v1.json`). A pasta `ia/` é ignorada pelo Git, então os desenhos não vão para o remoto.
- Ao subir o quadro à mão, defina antes `$env:EXCALIDRAW_DATA_DIR` com a mesma pasta. Sem a variável, o quadro fica só em memória e perde tudo ao parar. Confira com `npx -y mcp-excalidraw-server status`: o campo `durableStateEnabled` deve ser `true`.
- A API do quadro não tem autenticação. Mantenha o endereço em `127.0.0.1`.

## Um quadro por projeto

O quadro da porta 3000 é o geral. Cada projeto com quadro próprio guarda os dados em `<projeto>\excalidraw` e usa uma porta só dele, para um quadro não gravar no outro.

- **Claude Code:** crie um `.mcp.json` na raiz do projeto com o servidor `excalidraw`, a porta e o `EXCALIDRAW_DATA_DIR` dele. Ao abrir o Claude nessa pasta pela primeira vez, aprove o servidor; antes disso, vale o quadro geral. Não use `--scope local` em pasta sem Git próprio dentro de `dev`: a configuração passa a valer para o `dev` inteiro.
- **Codex:** crie `.codex\config.toml` no projeto com o bloco `[mcp_servers.excalidraw]` e os mesmos valores.
- **Abrir e fechar:** copie os dois `.bat` de `dev\ia\mcps\excalidraw` para o projeto, troque a porta e defina `EXPRESS_SERVER_URL` com o mesmo endereço.
- **Mover um quadro:** pare o servidor antes e copie `canvas-state-v1.json`.

## Trabalho em conjunto

1. Antes de alterar o quadro, leia o estado atual com `describe_scene`. Para rabiscos à mão livre (`freedraw`), que chegam só como traços, use `get_canvas_screenshot`.
2. Quando o usuário selecionar elementos e pedir algo sobre eles, use `get_selection` para saber quais são.
3. Prefira texto, formas e setas ligadas a desenho livre. Para diagramas de fluxo, `create_from_mermaid` monta o diagrama a partir de Mermaid. Ele precisa de uma aba do quadro aberta no navegador.
4. Antes de mudanças grandes, guarde uma versão com `snapshot_scene`. Para voltar, use `restore_snapshot`.
5. Para guardar um diagrama como documentação, exporte com `export_scene` (`.excalidraw`) ou `export_to_image` (PNG/SVG) para o repositório certo. Para compartilhar, `export_to_excalidraw_url` gera um link do excalidraw.com e publica o conteúdo: peça OK antes, conforme a [regra de aprovação](README.md#aprovação).

## Como escrever no quadro negro

Mesmo num rascunho rápido, capriche na escrita e no desenho. Quem bater o olho deve saber por onde começar, o que importa e como as ideias se ligam.

- **Dê um título que puxe a conversa.** “Por que o pedido aparece duas vezes?” já orienta a investigação. “Anotações” diz pouco. Escreva como quem explica em voz alta, com uma ideia por trecho e verbos concretos.
- **Escolha o desenho pela ideia.** Num brainstorm, espalhe as sugestões em volta da pergunta e aproxime as que se parecem. Para comparar opções, coloque-as lado a lado com os mesmos critérios. Num plano, desenhe o caminho até o objetivo e destaque o próximo passo.
- **Dê ritmo à leitura.** Use letra manuscrita legível, título grande, subtítulos menores e espaço entre grupos. Deixe frases soltas quando bastarem. Reserve caixas para agrupar, setas para mostrar relações e um círculo ou sublinhado para chamar atenção ao ponto principal.
- **Use cor com intenção.** Acompanhe o estilo que já existe e mantenha contraste com o fundo. Em fundo escuro, experimente texto claro, amarelo para a pergunta em aberto e azul-claro para a próxima ação. Escreva também o significado de cada destaque.

### Exemplo de investigação

No alto, escreva **“Um toque, dois pedidos?”**. Abaixo, desenhe um celular à esquerda e dois recibos à direita. Ligue os desenhos com uma seta e escreva **“Quantos envios saíram do app?”** sobre ela. Assim a dúvida fica exatamente onde falta evidência. Embaixo, sublinhe **“Próximo teste”** e complete com **“Tocar uma vez e contar as requisições no log”**.

Antes de terminar, confira o conjunto com `get_canvas_screenshot`. Veja se o olhar chega primeiro à ideia principal, se os textos cabem e se as setas apontam para o lugar certo. Corrija sobreposições e dê espaço para o usuário continuar desenhando.

## Teste de 13/12/2026

Com a persistência ligada, um retângulo criado pela CLI voltou depois de parar e reiniciar o servidor. Pelo MCP, `describe_scene` leu nove traços à mão livre feitos no navegador, e `get_canvas_screenshot` mostrou a palavra "teste".

## Ligações

- [Publicação e aprovação](README.md#aprovação)
- [MCPs locais](../mcps/README.md)
