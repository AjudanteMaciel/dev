# Wallpaper Engine

Imagem e máscara de contorno usadas no wallpaper **ASCII Digital Image (Adjustable)**, minha versão modificada do [ASCII Digital Image](https://steamcommunity.com/sharedfiles/filedetails/?id=3726135866) (Oficina, item 3726135866, de outro autor).

- `Retrato Encantado com Fumaça e Ouro.png`: imagem (`user_image`).
- `Retrato Neon de Contorno Monocromático.png`: máscara de contorno (`contour_mask`).

Como aplicar num PC novo: ver o setup do Windows em `workspace/AGENTS.md`.

## O projeto

O código **não fica neste repositório**: ele deriva do trabalho do autor original, e este repo é público.

- Projeto: `D:\SteamLibrary\steamapps\common\wallpaper_engine\projects\myprojects\ASCII-Ajustavel`
- Backup remoto **privado**: [AjudanteMaciel/wallpaper-ascii-ajustavel](https://github.com/AjudanteMaciel/wallpaper-ascii-ajustavel). A pasta do projeto é o próprio repositório; num PC novo, clonar direto em `projects\myprojects\ASCII-Ajustavel`. Manter privado enquanto o autor não autorizar.

O que a versão acrescenta ao original:

- Ajuste da imagem (cobrir, ajustar, esticar ou zoom/posição livre, com alinhamento e cor das bordas).
- Contorno reativo ao áudio a partir de uma máscara opcional.
- Brilho permanente da imagem.
- Ajuste de cor próprio (*Color Adjust*): saturação, contraste, gama (meios-tons), matiz e força de cada cor (vermelhos, amarelos, verdes, cianos, azuis e magentas).
- Limite do movimento de câmera em cada direção (esquerda, direita, cima e baixo; 0% trava o lado).
- Opção para desligar a animação de carregamento e correção do flash branco ao carregar.

O projeto já está limpo e pronto para publicar: textos em inglês, sem caminhos pessoais, padrões do original, crédito e link do original na descrição.

Na minha instalação, ajustar **Pixel Bundle** para 1 e **Parallax Frequency** para 0,3 (os padrões voltaram aos do original).

## Publicação: aguardando o autor

Em 07/12/2026 pedi permissão ao autor para publicar. **Não publicar antes da resposta.**

- **Se autorizar como item separado:** abrir no editor do Wallpaper Engine e usar **Compartilhar na Oficina**. Usar o `preview.gif` original. Se possível, colocar o nome do autor na descrição.
  - Só marcar o item dele como "item necessário" se ele pedir: o projeto não depende dele, e isso faria a pessoa baixar ~174 MB à toa.
- **Se me adicionar como colaborador:** enviar as mudanças como atualização do item dele, em vez de publicar outro.
- **Se negar ou não responder:** não publicar; no máximo, privado para uso próprio.

Não separar `lib/`, `src/` e `space.jpg` para carregar da pasta do item original: não resolve a permissão e deixa o projeto dependente do outro item.
