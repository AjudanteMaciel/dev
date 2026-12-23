# Eventos e lembretes no Google Agenda

Use o conector Google Calendar para consultar a agenda, marcar compromissos e configurar lembretes como notificações de eventos. Para pedidos de despertador, como “me acorde às 7h”, use o [MacroDroid](macrodroid.md).

## Acesso por agente

| Agente | Situação |
|--------|----------|
| Codex  | Conectado pelo conector Google Calendar do app do Codex (não aparece em `mcp_servers` do `~/.codex/config.toml`). Os nomes de ferramentas desta nota (`search_events`, `create_event` e outros) são os dele. |
| Claude | Ainda sem acesso. Ativar o conector Google Calendar em claude.ai, em Configurações > Conectores, e conferir com `claude mcp list`. Os nomes das ferramentas podem ser diferentes. |

Se um conector por agente deixar de bastar, a alternativa é um servidor MCP local do Google Agenda, configurado igual nos dois agentes, como já é feito com o `macrodroid`.

## Criar ou ajustar um lembrete

1. Identifique o compromisso, a data, o horário e a antecedência do aviso. Use o calendário principal (`primary`) e o fuso de Brasília (`America/Sao_Paulo`), salvo indicação diferente. Pergunte apenas o que faltar.
2. Pesquise os eventos do período com `search_events`. Se o pedido for “me avise 15 minutos antes da reunião”, localize a reunião e ajuste os avisos desse evento. Se houver mais de uma correspondência, confirme qual delas usar.
3. Siga a [regra de aprovação](README.md#aprovação) antes de criar, alterar ou excluir. Em uma série recorrente, confira se o pedido vale para uma ocorrência ou para a série.
4. Use `create_event` para criar ou `update_event` para alterar. Para um lembrete pessoal, omita convidados e link do Meet. Use `transparency` igual a `transparent` se o lembrete deve manter o horário livre.
5. Confira o resultado pelo identificador com `read_event`. Informe o título, a data, o horário, os avisos configurados e o link do evento.

## Configurar os avisos

Em `reminders.overrides`, cada aviso usa `minutes` para a antecedência em minutos e `method` para o canal. Use `popup` para notificação ou `email` para e-mail. Para avisar no início do evento, use zero minutos. Ao acrescentar um aviso, confira os existentes para preservá-los.

Exemplo de notificação dez minutos antes de um evento novo

```json
{
  "reminders": {
    "use_default": false,
    "overrides": [{"method": "popup", "minutes": 10}]
  }
}
```

## Conferir a sincronização com o celular

Se o usuário apagar um evento no celular e pedir uma conferência, consulte o identificador e pesquise o período. Se o evento ainda aparecer como `confirmed`, aguarde e consulte novamente. O estado `cancelled` e a ausência na busca de eventos ativos confirmam a exclusão. Uma solicitação de conferência autoriza apenas a consulta.

No teste de 13/12/2026, o evento “Teste de lembrete”, marcado para 15/12 às 9h, apareceu no celular. Após a exclusão pelo celular, a primeira consulta ainda mostrou o evento ativo. A consulta seguinte confirmou a exclusão no Google Agenda. O aviso das 8h50 foi configurado, mas o evento foi excluído antes do disparo.

## Ligações

- Usado pela skill `secretaria`
- [MacroDroid](macrodroid.md)
- [Publicação e aprovação](README.md#aprovação)
