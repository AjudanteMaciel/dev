# Biblioteca no Notion

Use a base privada Livros que quero ler. Cada livro é uma página. O campo `Livro` contém o título da obra, `Autor` contém o nome do autor e `Status` é uma seleção única.

O endereço da base e o identificador da fonte de dados ficam em `notion.local.md`, nesta pasta, fora do Git. Se o arquivo não existir, localizar a base pelo nome com a busca do conector.

## Acesso

Conecte o Notion ao espaço pessoal em cada aplicativo. No Codex, use o plugin Notion. No Claude, use o conector `claude.ai Notion`. Para conferir a conexão pelo terminal, execute `claude mcp get "claude.ai Notion"`. Em outro cliente MCP, conecte o [servidor do Notion](https://www.notion.com/help/notion-mcp) ao mesmo espaço.

Use o conector diretamente, sem abrir o navegador nas operações diárias. Se a sessão não mostrar as ferramentas após a conexão, inicie uma nova sessão e confira o acesso à base antes de gravar.

## Status e ícone

| Pedido | Status | Ícone da página |
|---|---|---|
| Adicionar à lista ou voltar para a fila | Quero ler | 📘 |
| Começar ou retomar a leitura | Lendo | 📖 |
| Marcar como concluído | Lido | ✅ |

Ao mudar o status, atualize também o ícone da página. Mantenha o título sem emoji. Uma mudança manual de status no Notion não aciona essa rotina. Não há automação configurada para sincronizar os dois campos.

## Consultar e atualizar

1. Consulte a fonte de dados indicada em `notion.local.md`. Para listar leituras em andamento, filtre por `Status` igual a `Lendo`.
2. Antes de adicionar ou editar, confira o título e o autor. Se a obra já existir, use a página encontrada. Em caso de dúvida entre homônimos, peça apenas o dado que falta.
3. Siga a [regra de aprovação](README.md#aprovação). Para cadastrar um livro, use `notion-create-pages` com a fonte de dados como destino. Sem indicação de leitura iniciada, use 📘 e `Quero ler`.
4. Para mudar a leitura, use `notion-update-page` com `update_properties`. Envie `properties.Status` e `icon` na mesma chamada. Preserve as anotações e os demais campos. Para corrigir só o ícone, envie apenas `icon` como alteração.
5. Leia a página novamente com `fetch` e confira título, autor, status e ícone. Responda com o link do livro e a mudança confirmada.

## Ligações

- Usado pela skill `secretaria`
- [Publicação e aprovação](README.md#aprovação)
