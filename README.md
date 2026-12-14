# Verdrak · Dragão Esmeralda

![Verdrak na cena de inspeção do Godot](preview.jpg)

Projeto independente para inspecionar o dragão em 3D, comparar a geometria de cada versão e experimentar suas animações.

## Abrir no Godot

1. [Baixe o ZIP desta branch](https://github.com/igorxs499-ops/Projeto1/archive/refs/heads/verdrak.zip) e extraia o conteúdo.
2. No gerenciador do Godot, importe o arquivo `project.godot`. O projeto foi verificado com Godot 4.7.2.
3. Pressione **F5**. Arraste para girar a câmera e use a roda do mouse para aproximar. Os menus permitem escolher animação, LOD e ângulo de inspeção.

Há dois perfis de luz. Use **Trocar luz** para passar da iluminação mais escura para o estúdio neutro. O ângulo **Cabeça** aproxima olhos, chifres, mandíbula e dentes.

## Modelos incluídos

| Variante | Triângulos | Atlas PBR |
| --- | ---: | --- |
| LOD 0 | 87.340 | 2.048 × 2.048 |
| LOD 1 | 55.988 | 2.048 × 2.048 |
| LOD 2 | 34.422 | 2.048 × 2.048 |
| LOD 3 | 24.748 | 2.048 × 2.048 |
| Mobile | 29.530 | 1.024 × 1.024 |

As cinco variantes têm 91 ossos e 17 clipes. As texturas de cor, normais, emissão e ORM vêm embutidas nos GLBs. Os níveis de detalhe são escolhidos manualmente na cena. A variante Mobile usa atlas e bake separados. O desempenho em aparelho Android e a integração à campanha de Ashen Requiem ainda precisam de validação.

Execute `godot --headless --import` e `godot --headless --script verificar.gd` para repetir os 214 testes de importação e reprodução de poses.
