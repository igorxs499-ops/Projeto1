# O Glomma em Salfrio

## Fontes e licenças

- O leito vem da malha Glomma.blend, na escala de um metro por unidade. O levantamento combina o sonar multifeixe NDH Glomma MBES 2021, o laser verde NDH Glomma CZMIL 2021 e o MDT nacional nas bordas de terra. Origem UTM 32N em 617400 E e 6571000 N, cotas NN2000. Dados adaptados de © Kartverket, CC BY 4.0. [Levantamento](https://storymaps.arcgis.com/stories/150dbf9c00ab4585bf54d7352da29a30) · [Catálogo de projetos](https://hoydedata.no/arcgis/rest/services/Prosjekt_DTM/ImageServer) · [Condições](https://www.kartverket.no/en/api-and-data/terms-of-use)
- O eixo de referência da NVE, ELVIS, vnrnfelt 002.Z, fornece a orientação da corrente e da câmera. A amostra de 6.778 m acompanha o baixo Glomma junto a Sarpsborg. A câmera percorre o interior do trecho para manter o enquadramento dentro da área levantada. [NVE](https://www.nve.no/kart/kartdata/vassdragsdata/elvenettverk-elvis/) · [Camada de percursos](https://kart.nve.no/enterprise/rest/services/Elvenett1/MapServer/1)
- Referências visuais da trilha Glommastien e da orla. A água sob luz difusa tende a refletir o céu e a mata nas vistas rasantes. Em água rasa a margem tem tonalidade de sedimento. As fotografias foram consultadas apenas como referência. [Visit Østfold](https://www.visitoestfold.com/sarpsborg/aktiviteter-og-attraksjoner/friluftsliv-i-sarpsborg/sykkelturer/) · [Arcanova](https://www.arcanova.no/blogg/glommastien-byr-p%C3%A5-unike-turstier-og-historiske-severdigheter-alt-i-ett)
- O ambiente panorâmico de Midgard usa Lago d'Isola, de Andreas Mischok, Poly Haven, CC0, arquivo HDR de 2K. O céu e as montanhas são uma escolha artística para a aldeia fictícia. [Fonte](https://polyhaven.com/a/lago_disola) · [Licença](https://polyhaven.com/license)

## Implementação e custo

Na versão 0.4.0, a mesma amostra de ondulação modulava cor e rugosidade. A direção predominante, a mistura cíclica de texturas e o reflexo dependente do renderizador acentuavam faixas parecidas com dobras.

O material 0.4.1 continua opaco. Dois campos de inclinação em direções diferentes movimentam apenas a normal, com advecção ao longo do eixo e velocidades de propagação distintas. Ondas acrescenta um terceiro conjunto de marolas finas. A cor do sedimento é independente dessas inclinações e desaparece com a profundidade por extinção exponencial por canal. No raso, o material amostra os seixos com uma pequena distorção. [Mark Finch, GPU Gems](https://developer.nvidia.com/gpugems/gpugems/part-i-natural-effects/chapter-1-effective-water-simulation-physical-models)

O reflexo amostra o mesmo panorama HDR do céu. A contribuição sobe nos ângulos rasantes conforme a aproximação de Fresnel com 2,04% de refletância normal para água. O próprio mapa de altitude da malha fornece a profundidade e a distância até terra. A margem atenua o ambiente, sem calcular reflexos individuais para os objetos próximos. A iluminação direta preserva o brilho do sol. No Econômico, a normal usa uma amostra estática e a opção Reflexos fica desativada por padrão. O nível de 0,25 m e as velocidades são parâmetros artísticos. [Google Filament, refletância de dielétricos](https://google.github.io/filament/main/materials.html#materialdefinitions/parameterreflectance) · [Shaders espaciais do Godot 4.7](https://docs.godotengine.org/en/4.7/tutorials/shaders/shader_reference/spatial_shader.html) · [Desempenho 3D](https://docs.godotengine.org/en/4.7/tutorials/performance/optimizing_3d_performance.html)

A conversão usa X = Este local − 279, Z = 665 − Norte local, Y = cota. A malha de jogo reduz a densidade da grade de 2 m no fundo e em terra, normalmente para 8 m. Conserva mais vértices perto da margem e da aldeia. A faixa de encaixe aproveita o solo da vila e seus colisores. O terreno além das medições é uma extensão artística. O GLB mantém a parte submersa para inspeção. O jogo desativa as faces do fundo cobertas pela água opaca. Os setores de 360 m permitem descarte pelo campo de visão. A vegetação distante reaproveita quatro pinheiros renderizados no Blender.

## Reconstrução dos dados

O projeto Godot já contém GLB, texturas e percurso pré-calculados. Para atualizar o recorte usando os originais da produção, execute na raiz do projeto com Blender 4.3.2 e Python com NumPy, SciPy e Pillow.

```sh
blender -b Glomma.blend -P blender/salfrio/extrair_glomma.py -- levantamento.npz
python3 tools/glomma.py levantamento.npz
blender -b Pinheiros-de-Salfrio.blend -P blender/salfrio/margens.py
godot --headless --import
```
