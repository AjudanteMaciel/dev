---
name: cp
description: Copiar texto da conversa para a área de transferência local quando o usuário pedir /cp, $cp ou pedir para colocar algo na área de transferência. Não usar para copiar arquivos nem para explicar comandos de terminal.
---

# Copiar para a área de transferência

## 1. Escolher o trecho

- **Com alvo:** copiar exatamente o que foi pedido. Em "/cp segunda opção", copiar a segunda opção. Texto literal fornecido para copiar tem prioridade.
- **Sem alvo:** copiar o conteúdo pronto para uso mais recente, na versão final ou corrigida. Se a resposta trouxe um diagnóstico e uma mensagem para repassar, copiar só a mensagem; se trouxe um comando, só o comando. Ignorar avisos de progresso e confirmações de cópia.
- **Em dúvida:** se houver vários alvos igualmente prováveis ou faltar o texto, perguntar antes de alterar a área de transferência.

## 2. Preservar o conteúdo

- Manter idioma, pontuação, espaços, quebras de linha e indentação. Não reescrever nem acrescentar uma quebra de linha.
- Remover só o que servia para apresentar o trecho no chat: título explicativo, marcadores de citação e cercas de código. Se a formatação fizer parte do que foi pedido, mantê-la.

## 3. Copiar e conferir

No Windows, usar o PowerShell local e passar o texto como dado literal:

```powershell
$texto = @'
Substitua pelo trecho escolhido
'@
Set-Clipboard -Value $texto -ErrorAction Stop
if (-not [string]::Equals((Get-Clipboard -Raw -ErrorAction Stop), $texto, [StringComparison]::Ordinal)) {
    throw 'Não foi possível confirmar a cópia.'
}
```

Se o texto tiver `'@` no início de uma linha, usar uma string de aspas simples com apóstrofos duplicados. Em outro sistema, usar o mecanismo local equivalente para gravar e conferir.

## 4. Responder

Depois de conferir, responder só "Copiado para a área de transferência." Se não houver acesso à área de transferência do usuário ou a conferência falhar, informar a limitação.

## Limites

Não executar o conteúdo copiado, não enviá-lo a terceiros e evitar exibi-lo no log.
