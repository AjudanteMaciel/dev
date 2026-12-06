# Ferramentas

Ferramentas avulsas que uso fora dos projetos. A coluna **Sistema** diz onde cada uma roda; o passo a passo de instalação no setup fica em [`workspace/AGENTS.md`](../workspace/AGENTS.md).

| Ferramenta                             | Sistema                            | Versionada?                   | O que faz                                              |
|----------------------------------------|------------------------------------|-------------------------------|--------------------------------------------------------|
| [Everything](#everything)              | Windows                            | Não (pasta ignorada pelo Git) | Busca instantânea de arquivos e tamanhos de pastas     |
| [NotAFK](#notafk)                      | Windows                            | Código sim, executável não    | Mexe o mouse em círculo para evitar status de ausente  |
| [umentor_query.txt](#umentor_querytxt) | Qualquer um (console do navegador) | Sim                           | Extrai a transcrição de uma aula da plataforma uMentor |

## Everything

- **Sistema:** Windows.
- **Pasta:** `Everything/`, ignorada pelo Git. Tem o executável portátil, o índice (`Everything.db`) e a configuração (`Everything.ini`), que são locais de cada máquina.
- **Versão em uso:** 1.5 (portátil, x64), com o serviço `Everything` e início com o Windows.
- **Para que serve:** pesquisa de arquivos por nome em tempo real. Também fornece o tamanho das pastas para o mod *Better file sizes in Explorer details* do Windhawk, por isso o índice precisa ter **Indexar tamanho da pasta** ativado.
- **Instalação:** veja o passo do Everything na seção Windows do `workspace/AGENTS.md`. No Linux, use as ferramentas próprias da distribuição (por exemplo `plocate` ou o FSearch); o Everything não tem versão para Linux.

## NotAFK

- **Sistema:** Windows (x64).
- **Pasta:** `NotAFK/`. O código C# (.NET 9) é versionado; `bin/`, `obj/` e `publish/` são gerados na compilação e ignorados.
- **Para que serve:** move o cursor em um pequeno círculo até um clique do mouse. Detalhes em [`NotAFK/README.md`](NotAFK/README.md).

## umentor_query.txt

- **Sistema:** qualquer um com navegador, pois roda no console de desenvolvedor (F12).
- **Para que serve:** com a transcrição de uma aula do uMentor aberta, rola a lista inteira, junta os trechos com o horário de cada um e copia o resultado para a área de transferência.
- **Como usar:** cole o conteúdo do arquivo no console da página da aula e aperte Enter.
