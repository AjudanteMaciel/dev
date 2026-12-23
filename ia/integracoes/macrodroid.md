# Alarmes no Android com o MacroDroid

Use a ferramenta `criar_alarme` do servidor MCP `macrodroid` para acionar o despertador do celular. A conexão é direta pelo MCP do dispositivo, sem webhook ou servidor local.

## Criar um alarme

A ferramenta exige dois campos. `minutos` é um inteiro com o tempo até o alarme e `titulo` é o texto que identifica o alarme. Se o usuário não indicar um título, use `Alarme`.

- **Duração** — Para “daqui a 2 minutos”, envie exatamente `2`. Não converta a duração em horário nem arredonde para o próximo minuto do relógio.
- **Horário fixo** — Calcule os minutos restantes até o horário solicitado no fuso do celular, considerando a virada do dia. Por exemplo, das 23h50 à 0h10 são 20 minutos. Se houver fração de minuto, informe a aproximação. A ferramenta aceita apenas minutos inteiros.

Siga a [regra de aprovação](README.md#aprovação). Se o pedido já autoriza a criação, envie uma única chamada. Para “Teste Alethe” daqui a dois minutos, use

```json
{"minutos": 2, "titulo": "Teste Alethe"}
```

Informe a duração, o título e a resposta recebida. Com **Enviar resposta** marcado, “Solicitação de alarme recebida” confirma apenas o início da macro. Se houver dúvida sobre a entrega, confira o Relógio com o usuário antes de repetir a chamada.

## Configuração e diagnóstico

- No MacroDroid, configure o gatilho **Ferramenta de IA (MCP)** com o nome `criar_alarme`. Na ação **Definir alarme**, use a variável de minutos como tempo até o alarme e a de título como identificação. O tipo é definido na macro. Salve e ative a macro.
- Se aparecer `Missing required parameter 'titulo'`, inclua o título na chamada. Mantenha esse parâmetro no gatilho.
- Codex e Claude usam o mesmo servidor HTTP `macrodroid`, com a URL privada exibida pelo gatilho. Quem possui essa URL pode executar as macros expostas. Mantenha a URL fora de mensagens, capturas e arquivos do repositório.
  - **Codex:** seção `[mcp_servers.macrodroid]`, chave `url`, em `~/.codex/config.toml`.
  - **Claude:** `claude mcp add --transport http --scope user macrodroid <URL>`, gravado em `~/.claude.json`. Para trocar a URL, remova antes com `claude mcp remove macrodroid -s user`. Ao configurar a partir do Codex, copie a URL de um arquivo para o outro sem exibi-la. Depois, reconecte pelo `/mcp`.
  - Para conferir, a ferramenta `criar_alarme` deve pedir `minutos` e `titulo`. Se pedir `hora`, `minuto` e `simular`, o cliente ainda aponta para o servidor local antigo (`dev\ia\mcps\macrodroid\servidor-antigo\server.mjs`, que depende de webhook e do `configurar.ps1`). Troque pelo servidor HTTP.
- Se houver erro 404, confira se a macro foi salva e está ativa e se a URL configurada continua válida. Consulte a lista de ferramentas do MCP e confira o nome e os parâmetros sem disparar o alarme.

## Teste de 13/12/2026

Após a mudança para duração em minutos, o MacroDroid rejeitou o pedido sem título. Às 06:04:53, a chamada do exemplo com os dois campos recebeu a resposta “Solicitação de alarme recebida”.

## Ligações

- Usado pela skill `secretaria`
- [Publicação e aprovação](README.md#aprovação)
