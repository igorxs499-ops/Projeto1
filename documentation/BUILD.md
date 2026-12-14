# Compilação e continuidade

O projeto usa GDScript e um único ponto de entrada em `scenes/requiem.tscn`. A cena monta o setor carregado, os atores, o áudio, a câmera e a interface. Os dados de narrativa e balanceamento estão em `resources/chronicle.gd`. O estado persistente fica em `scripts/rpg/record.gd`. A camada de UI usa coordenadas lógicas de 1280 × 720 e expansão conforme a janela. A cena de cada região é construída em `scripts/world/district.gd`, com instâncias das peças do GLB, lotes MultiMesh, corpos de colisão simplificados e uma NavigationMesh por setor. O controle de movimento e a máquina de combate ficam em `scripts/player/`, a percepção e os padrões dos inimigos em `scripts/ai/`.

## Requisitos

- Godot 4.7.2 padrão e modelos oficiais de exportação da mesma versão, instalados pelo gerenciador do editor. O pacote de modelos usado teve SHA-256 `f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011`.
- Para Android, instale as ferramentas oficiais do SDK e configure no editor os caminhos de Java e Android SDK. A máquina de produção utilizou Java 21, Android Build Tools 36.0.0 e Platform Tools. Coloque a pasta de Build Tools no PATH para usar `apksigner` e `zipalign`. A exportação padrão dispensa Gradle personalizado. Para release, forneça a sua chave de assinatura pelas variáveis `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` e `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`. A chave de teste desta entrega não acompanha os arquivos.
- Para recriar a arte, use Blender 4.3.2 com o exportador glTF incluído, Python 3 com NumPy, SciPy e Pillow, além de FFmpeg com libvorbis. Não há dependência de modelos externos. Bash, Python 3, unzip e GNU timeout são necessários para a automação Linux.

## Comandos

Na raiz do projeto, `bash tools/build.sh` verifica a estrutura de cada GLB, importa o projeto e executa as duas baterias de testes. A pasta de trabalho padrão é `builds/` e pode ser alterada por `BUILD_DIR`. Os testes escrevem em espaços reservados de número 94 a 96 numa pasta de dados de teste. Para exportar, passe os alvos desejados.

```sh
bash tools/build.sh Linux Windows
bash tools/build.sh Android
bash tools/build.sh --art --pictures Android Linux Windows
```

A opção `--art` sobrescreve as texturas, trilhas, modelos .blend e GLBs produzidos pelos geradores. Preserve alterações artísticas manuais em uma cópia ou branch antes de usá-la. A opção `--pictures` requer uma sessão gráfica ou framebuffer virtual com OpenGL. Ela gera pranchas em dois ângulos e capturas da campanha. Em um sistema com outro nome de executável, use as variáveis `GODOT` e `BLENDER`. Para exportar diretamente use `godot --headless --export-release Android builds/Ashen-Requiem.apk`, após criar `builds/`, importar e configurar as credenciais.

## Arte e verificação

- `tools/surfaces.py` sintetiza sete famílias de superfícies com três mapas cada. Os materiais do Blender usam o Principled BSDF e metalicidade por material. O glTF incorpora essas imagens, que o importador extrai nas pastas de cada biblioteca. O perfil de importação usa mipmaps e compressão S3TC ou ETC2.
- `blender/scripts/forge.py` contém a construção de malhas, UVs, grupos de vértices, recálculo de normais, triangulação e empacotamento. `abbey.py` e `relics.py` criam o cenário. `vigils.py` cria o armature, peças de vestuário, variações dos chefes e ações. Os dois arquivos em `blender/source_models/` preservam as peças no sistema de coordenadas de montagem. No Blender, oculte as peças sobrepostas e isole o objeto desejado com a visualização local. Selecione a armadura e uma ação no editor de ações para inspecionar movimentos.
- Para rodar um gerador separadamente, execute `blender --background --python-exit-code 1 --python blender/scripts/abbey.py` ou troque o caminho por `blender/scripts/vigils.py`. Execute a partir da raiz. As coordenadas usam metros, Z para cima no Blender e Y no Godot.
- `tools/verify.py` lê os blocos binários dos arquivos GLB, checa índices, valores finitos, atributos UV, pesos normalizados e animações, e grava hashes em `documentation/assets-verified.json`. A verificação não substitui a avaliação humana de proporções e movimento.
- `tools/music.py` produz música e efeitos sonoros por síntese. A licença da fonte Cinzel está em `Cinzel-OFL.txt`. Para referência anatômica das articulações foi consultada a seção [8.2 de Anatomy & Physiology 2e](https://open.oregonstate.education/aandp/chapter/8-2-bones-of-the-upper-limb/). Nenhuma imagem do livro foi usada.
