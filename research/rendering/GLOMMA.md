# O Glomma em Salfrio

## Fontes e licenças

- O leito vem da malha Glomma.blend, na escala de um metro por unidade. O levantamento combina o sonar multifeixe NDH Glomma MBES 2021, o laser verde NDH Glomma CZMIL 2021 e o MDT nacional nas bordas de terra. Origem UTM 32N em 617400 E e 6571000 N, cotas NN2000. Dados adaptados de © Kartverket, CC BY 4.0. [Levantamento](https://storymaps.arcgis.com/stories/150dbf9c00ab4585bf54d7352da29a30) · [Catálogo de projetos](https://hoydedata.no/arcgis/rest/services/Prosjekt_DTM/ImageServer) · [Condições](https://www.kartverket.no/en/api-and-data/terms-of-use)
- O eixo de referência da NVE, ELVIS, vnrnfelt 002.Z, fornece a orientação da corrente e da câmera. A amostra de 6.778 m acompanha o baixo Glomma junto a Sarpsborg. A câmera percorre o interior do trecho para manter o enquadramento dentro da área levantada. [NVE](https://www.nve.no/kart/kartdata/vassdragsdata/elvenettverk-elvis/) · [Camada de percursos](https://kart.nve.no/enterprise/rest/services/Elvenett1/MapServer/1)
- Referências visuais da trilha Glommastien e da orla. A água sob luz difusa tende a refletir o céu e a mata nas vistas rasantes. Em água rasa a margem tem tonalidade de sedimento. As fotografias foram consultadas apenas como referência. [Visit Østfold](https://www.visitoestfold.com/sarpsborg/aktiviteter-og-attraksjoner/friluftsliv-i-sarpsborg/sykkelturer/) · [Arcanova](https://www.arcanova.no/blogg/glommastien-byr-p%C3%A5-unike-turstier-og-historiske-severdigheter-alt-i-ett)
- O ambiente panorâmico de Midgard usa Lago d'Isola, de Andreas Mischok, Poly Haven, CC0, arquivo HDR de 2K. O céu e as montanhas são uma escolha artística para a aldeia fictícia. [Fonte](https://polyhaven.com/a/lago_disola) · [Licença](https://polyhaven.com/license)

## Implementação e custo

A superfície é opaca, para evitar uma segunda renderização do cenário ou a cópia da tela nos dispositivos móveis. A grade segue as margens do levantamento e recebe atributos de profundidade, distância da margem e tangente do curso. A resposta à profundidade combina sedimento, tons verdes, realces e pequenas faixas de espuma. O brilho especular usa a iluminação direcional e a radiância do panorama. O ângulo de incidência e uma aproximação da sombra da mata modulam a contribuição do céu. As reflexões de objetos móveis e a refração do fundo não são simuladas.

O mapa periódico de inclinações é calculado antes da exportação. A fase dupla do shader conduz as marolas nas curvas. O perfil com ondas acrescenta deslocamento vertical e ondulação fina de vento. O modo estático congela as fases. O nível de 0,25 m foi definido pelo cais de Salfrio. Ele e as velocidades são parâmetros visuais, sem calibração hidrodinâmica. [Mark Finch, GPU Gems](https://developer.nvidia.com/gpugems/gpugems/part-i-natural-effects/chapter-1-effective-water-simulation-physical-models) · [Transparência no Godot 4.7](https://docs.godotengine.org/en/4.7/tutorials/3d/3d_rendering_limitations.html) · [Desempenho 3D](https://docs.godotengine.org/en/4.7/tutorials/performance/optimizing_3d_performance.html)

A conversão usa X = Este local − 279, Z = 665 − Norte local, Y = cota. A malha de jogo reduz a densidade da grade de 2 m no fundo e em terra, normalmente para 8 m. Conserva mais vértices perto da margem e da aldeia. A faixa de encaixe aproveita o solo da vila e seus colisores. O terreno além das medições é uma extensão artística. O GLB mantém a parte submersa para inspeção. O jogo desativa as faces do fundo cobertas pela água opaca. Os setores de 360 m permitem descarte pelo campo de visão. A vegetação distante reaproveita quatro pinheiros renderizados no Blender.

## Reconstrução dos dados

O projeto Godot já contém GLB, texturas e percurso pré-calculados. Para atualizar o recorte usando os originais da produção, execute na raiz do projeto com Blender 4.3.2 e Python com NumPy, SciPy e Pillow.

```sh
blender -b Glomma.blend -P blender/salfrio/extrair_glomma.py -- levantamento.npz
python3 tools/glomma.py levantamento.npz
blender -b Pinheiros-de-Salfrio.blend -P blender/salfrio/margens.py
godot --headless --import
```
