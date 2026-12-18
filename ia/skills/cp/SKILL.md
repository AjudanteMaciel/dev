---
name: cp
description: Copiar texto da conversa para a área de transferência local quando o usuário pedir /cp, $cp ou pedir para colocar algo na área de transferência. Não usar para copiar arquivos nem para explicar comandos de terminal.
---

# Copiar para a área de transferência

Com um alvo explícito, copie exatamente o trecho solicitado. Por exemplo, em “/cp segunda opção”, selecione a segunda opção. Texto literal fornecido para copiar tem prioridade.

Sem argumento, escolha o conteúdo pronto para uso mais recente da conversa. Prefira a versão final ou corrigida. Se a resposta trouxe um diagnóstico e uma mensagem para repassar, copie só a mensagem. Se trouxe um comando, copie só o comando. Ignore avisos de progresso e confirmações de cópia.

Preserve idioma, pontuação, espaços, quebras de linha e indentação. Remova apenas os elementos usados para apresentar o trecho no chat, como título explicativo, marcadores de citação e cercas de código. Preserve a formatação quando fizer parte do conteúdo solicitado. Não reescreva nem acrescente uma quebra de linha.

Se houver vários alvos igualmente prováveis ou faltar o texto, pergunte qual copiar antes de alterar a área de transferência. Não execute o conteúdo nem o envie a terceiros.

No Windows, use PowerShell local. Passe o texto como dado literal, por exemplo com uma here-string de aspas simples. Se o texto contiver o delimitador de fechamento no início de uma linha, use uma string de aspas simples com apóstrofos duplicados.

```powershell
$texto = @'
Substitua pelo trecho escolhido
'@
Set-Clipboard -Value $texto -ErrorAction Stop
if (-not [string]::Equals((Get-Clipboard -Raw -ErrorAction Stop), $texto, [StringComparison]::Ordinal)) {
    throw 'Não foi possível confirmar a cópia.'
}
```

Em outro sistema, use o mecanismo local equivalente para gravar e conferir. Evite exibir o conteúdo no log. Só confirme após conferir, com “Copiado para a área de transferência.” Se não tiver acesso à área de transferência do usuário ou a verificação falhar, informe a limitação.
