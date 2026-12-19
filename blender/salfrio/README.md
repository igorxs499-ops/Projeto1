# Produção Blender de Salfrio 0.3

Execute `blender -b -P blender/salfrio/fogueira.py` para criar a fonte editável do fogo, renderizar a fogueira e gerar os 24 fotogramas de jogo. A saída da maquete fica em `../output/salfrio-otimizado`; os quadros intermediários ficam em `../work/salfrio-v3/fogo`. Depois execute `python blender/salfrio/atlas_fogo.py` com Pillow, NumPy e SciPy.

`cenarios.py` deriva o cenário estático da maquete Salfrio-Vilarejo-Vegetacao.blend da versão 0.2, com os módulos auxiliares da oficina preservados em `../work/vilarejo` e `../work/salfrio-v2` deste ambiente. `atlas.py` reduz e reúne os mapas da arquitetura. `equipamento.py` usa os GLB LOD1 do Machado do Vau e do Escudo de Salfrio. O projeto já inclui as exportações necessárias para executar e exportar a versão 0.3.
