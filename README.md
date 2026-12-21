# NORDHEIM · 0.4.1

**[Baixar APK Android ARM64](https://github.com/igorxs499-ops/Projeto1/raw/refs/tags/nordheim-v0.4.1-midia/android/nordheim-v0.4.1/Nordheim-Glomma-0.4.1-arm64.apk)** · [Notas da versão](https://github.com/igorxs499-ops/Projeto1/releases/tag/nordheim-v0.4.1)

![Glomma 0.4.1 no Godot Mobile](documentation/capturas/glomma-0.4.1.jpg)

**O voto do barqueiro** é a primeira missão jogável do projeto. Uma campanha offline em terceira pessoa, com uma área curta de Midgard em desenvolvimento. O projeto usa Godot 4.7.2 estável, GDScript e Blender 4.3.2. Os modelos e as animações são protótipos internos.

A atualização 0.4.1 refaz a superfície do Glomma com marolas cruzadas, reflexo dependente do ângulo e fundo visível no raso. O Glomma passa pelo cais de Salfrio. Vire para o rio atrás do ponto inicial e siga pela passarela central. Use **Explorar o Glomma** para acompanhar o curso em um passeio de câmera. Arraste a tela para olhar em volta. Os botões avançam, recuam, pausam e devolvem o controle do personagem no cais. No PC, use E para iniciar, o botão central para olhar e Esc para voltar.

Os ajustes de água oferecem Estática, Corrente e Ondas. O perfil Médio começa com Corrente e reflexos do céu. O Econômico prioriza a superfície estática. A opção de adaptação da resolução continua a depender da escolha do jogador.

[Dados geográficos e arte](research/rendering/GLOMMA.md) · [Testes da versão 0.4](documentation/GLOMMA-0.4.md)

A versão 0.3 integra fogo animado, colisões para a arquitetura e o mobiliário, soleiras transitáveis e novos encaixes para o machado e o escudo. A arquitetura usa lotes com um atlas compartilhado.

Salfrio integra o vilarejo de 13 construções ao mapa jogável. Os seis modelos de gramíneas, seis de arbustos e vinte variantes de pinheiro-silvestre são agrupados por setores. A grama dobra ao passar e o chão registra a pressão das botas durante a sessão.

## Início rápido

Abra este diretório no gerenciador de projetos do Godot 4.7.2, espere a importação e pressione F5. No menu, escolha **Novo jogo**. Aproxime-se da personagem assinalada pelo losango. Fale com Yrsa, aceite o pedido, colha raízes junto ao caminho e siga pelo portão norte. Enfrente o vigia e o guardião da clareira. Depois volte até a barqueira para entregar a pedra. O objetivo muda ao concluir a missão.

No celular em paisagem, arraste na esquerda para andar e na direita para girar a câmera. Desloque totalmente o direcional para correr. Segure Defesa para bloquear. Inicie a defesa até 230 ms antes do impacto para aparar. O golpe pesado consome 36 de resistência e o leve consome 16. Selecione Alvo ao se aproximar de um inimigo. O botão de diálogo ou coleta aparece por proximidade. Na Bolsa, arraste o modelo para girá-lo. Toque nas opções gráficas para alternar valores. Os ajustes são persistidos no aparelho.

| Comando | PC | Controle |
|---|---|---|
| Andar e correr | WASD e Shift | Analógico esquerdo e botão L3 |
| Câmera | Arrastar com botão central | Analógico direito |
| Ataque e ataque pesado | F ou clique esquerdo, R | X, RB |
| Bloqueio e aparo | G ou botão direito | LB |
| Esquiva e salto | Q, Espaço | B, A |
| Fixar alvo | Tab | R3 |
| Interagir e curar | E, H | Y, direcional para cima |
| Bolsa e pausa | I, Esc | Select, Start |
| Escolher no menu | Mouse ou setas e Enter | Direcional e A, B volta |

No menu de pausa, **Salvar ou carregar** oferece um slot automático e dois manuais. O automático registra início, coleta, missão, derrotas de inimigos, comércio e suspensão no Android. Continuar abre o automático. Para escolher outro registro, use Carregar jogo. O salvamento usa a pasta de dados do aplicativo.

## Código e arte

- O ponto de entrada é `scenes/worlds/midgard.tscn`. O vale, a interface e os personagens são montados em tempo de execução. O editor mostra a raiz vazia até executar a cena.
- `scripts/core` integra os sistemas. `scripts/combat/fighter.gd` articula as malhas e calcula alcance e oclusão. `scripts/ai` controla patrulha e ataque. `scripts/quests` guarda a progressão. A interface usa fontes próprias e desenho por código.
- `resources/*.tres` define itens. `Bag` aplica lotes sobre cópias e `Gear` valida os vínculos. `Archive` usa variantes sem objetos e SHA-256 para detectar corrupção acidental. Não é um mecanismo contra adulteração deliberada.
- `assets/environments/salfrio` contém o GLB por conjunto de estruturas, a malha de terreno, a implantação e a grade de altura. `assets/vegetation/salfrio` contém as bibliotecas de jogo. Os três arquivos Blender da aldeia, gramíneas e arbustos acompanham esta versão. `python tools/som.py` regenera o áudio com NumPy e SciPy.
- Consulte [direção artística](documentation/DIRECAO.md), [validação original](documentation/VALIDACAO.md), [pesquisa da vegetação e solo](research/environments/SALFRIO-VEGETACAO.md), [fontes por tema](research/README.md) e [regras do projeto](AGENTS.md).

## Verificação e medição

Execute na raiz com a versão indicada do Godot no PATH.

```sh
tools/qa.sh
godot --rendering-method gl_compatibility --resolution 800x450 --audio-driver Dummy -s tests/cais.gd -- --profile=2
godot --headless --fixed-fps 60 -s tests/salfrio.gd
godot --audio-driver Dummy --rendering-method mobile -s tests/visual.gd
godot --rendering-method mobile --resolution 854x480 --audio-driver Dummy -- --bench --profile=0 --seconds=30
godot --rendering-method gl_compatibility --resolution 854x480 --audio-driver Dummy -- --bench --profile=0 --seconds=30
```

A captura usa um dispositivo de renderização e uma tela real ou virtual. A opção --headless usa o driver gráfico fictício, adequado apenas aos testes de lógica. O percurso de `benchmarks/travessia.tscn` aceita perfis de 0 a 5. O relatório mais recente fica em `user://benchmark.json`. Copie-o após cada corrida. A cena de medição move a câmera e mantém o combate suspenso.

Para Android, configure JDK, SDK Android, plataforma, ferramentas de compilação 36.0.0 e os templates 4.7.2 no editor. Use ANDROID_HOME e execute `tools/apk.sh` após importar o projeto. O script exporta e verifica uma versão debug. As chaves ficam fora do Git. Para PC, use `godot --headless --export-debug Linux` ou `godot --headless --export-debug Windows`.

Para o ensaio de 30 minutos, abra a versão debug em um aparelho de teste autorizado, execute `tools/device.sh` em um computador com ADB e inicie a medição prolongada nas configurações. O script lê dados disponíveis via ADB e grava em builds/. Verifique a hora do JSON para excluir uma medição anterior. Anote brilho, carga, alimentação, resolução, versão Android e temperatura ambiente. O estado térmico e a bateria são indicadores. Medir a GPU com captura própria e o consumo energético com instrumentação adequada.

## Licenças

Motor Godot sob licença MIT em `resources/NOTICE.txt`. Fontes Cinzel e Lato com arquivos OFL em `assets/ui`. As texturas e a iluminação de ambiente do Poly Haven são CC0. Veja o manifesto de procedência em research/. O pacote não concede uma licença aberta geral ao jogo. Revisar avisos de terceiros antes da distribuição comercial.
