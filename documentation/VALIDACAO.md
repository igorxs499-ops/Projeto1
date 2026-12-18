# NORDHEIM · Relatório da entrega 0.1.0

**Resultado** — A fundação executa uma missão curta e tem cobertura automatizada dos fluxos principais. A aprovação se limita às verificações descritas abaixo. A produção visual, a campanha e a homologação móvel continuam abertas.

## Ambiente e fontes

O diretório de trabalho estava sem projeto ou Git. Encontrados Godot 4.7.2 stable ed1daf0bf, Blender 4.3.2, Linux x86-64 Debian 13 e OpenJDK 21. Acesso verificado à documentação e aos recursos de referência. Não havia SDK Android, templates nem utilitário game-dev. O trabalho foi feito com Godot, Blender em segundo plano, ferramentas Android e rotinas próprias de teste. O arquivo de templates oficial passou na verificação SHA-512 publicada para a mesma versão. Ferramentas de compilação 36.0.0 e Platform Tools 37.0.3 foram preparadas localmente para a exportação. ADB sem aparelho conectado. Ambiente sem dispositivo gráfico físico exposto, com Xvfb e Mesa llvmpipe. O relógio nos JSON é o do executor.

## Evidências funcionais

| Ensaio | Resultado | Limite da conclusão |
|---|---|---|
| Importação e inicialização | Godot carregou o projeto, a cena inicial e o modo de toque sem erros de script na rodada final | Sem certificação de plataforma |
| tests/suite.gd | 33 verificações passaram | Lotes inválidos, IDs e slots, divisão, fusão, peso, saldo, consumo, backup, arquivo parcial, migração sintética v1, rejeição de v3, perfis e adaptação |
| tests/game.gd | 20 verificações passaram | Movimento por toque sintético, física da ponte, conversa, compra, coleta, equipamento, aparo, esquiva, antecipação e dano, guardião, recompensa e restauração. O teste posiciona o ator perto de alguns alvos para isolar interações |
| tests/visual.gd | Onze capturas do Godot em Mobile | Tela virtual de 1280 × 720. O modo de toque é forçado. As cenas de inspeção usam reposicionamento para comparação |
| Linux x86-64 | Executável debug com dados incorporados abriu em modo sem tela e com Compatibility | Imagem em capturas/linux_compatibility.png. Áudio de teste desligado |
| Windows x86-64 | Exportação debug PE32+ com dados incorporados | Não executada em Windows |
| Android ARM64 | APK debug assinado e conferido | Não instalado ou executado em Android |

O protótipo recebeu ajustes após inspeção visual. O primeiro ensaio apresentou estouro de luz na neve, picos excessivamente agudos, fundo branco no menu, texto de controles cortado e uma costura no anel de montanhas. Foram ajustados luz, neblina, continuidade angular, retenção da textura de gradiente e largura do texto. A vitrine 3D foi isolada do cenário. As colisões acompanham a quantidade de árvores visíveis. A execução sem dispositivo de áudio pula a reprodução para evitar a retenção de uma instância no driver Dummy. A mixagem real ainda precisa ser ouvida em dispositivo.

## Ensaios de desempenho

Percurso de câmera automatizado no jogo pelo editor, modo Econômico, 854 × 480, escala interna 50%, limite de 30 FPS, adaptação desligada. O roteiro deixa o combate suspenso. Dois ensaios curtos, um por renderizador. Mesmo servidor Linux, renderização por software llvmpipe LLVM 19.1.7. Versão medida após corrigir a janela de aquecimento e antes dos ajustes finais de costura da montanha, colisões da vegetação e posição dos botões. JSON originais nesta pasta.

| Medida | Mobile, Vulkan | Compatibility, OpenGL |
|---|---:|---:|
| Aquecimento excluído | 3,15 s | 2,01 s |
| Duração medida | 30,04 s | 30,09 s |
| Quadros | 593 | 650 |
| FPS médio | 19,74 | 21,60 |
| Mediana | 48,09 ms | 40,56 ms |
| p95 | 72,04 ms | 83,95 ms |
| p99 | 138,47 ms | 98,32 ms |
| Pior intervalo | 245,99 ms | 106,93 ms |
| Acima de 33,33 ms | 593 | 567 |
| Pico de chamadas de desenho | 117 | 242 |
| Pico de primitivas | 119.691 | 119.695 |
| Pico de memória estática do motor | 51,67 MiB | 42,74 MiB |
| Pico de memória gráfica reportada | 47,13 MiB | 29,02 MiB |

Nenhum ensaio atingiu 30 FPS no servidor. Compatibility teve média maior e p95 pior. Não há evidência suficiente para mudar a preferência por Mobile em Android. Os intervalos usam relógio monotônico entre chamadas do processamento, com separação de quadros inteiros no aquecimento. Contadores de memória e de processamento do motor não medem memória residente total, tempo dedicado da GPU, bateria ou estabilidade térmica. A medição não habilita uma declaração sobre o Galaxy A36. As metas de 30 e 60 FPS, testes térmicos de 30 minutos e perfilamento de GPU continuam pendentes.

## Pacote Android

- Identificador provisório org.nordheim.mare, versão 0.1.0, código 1, SDK mínimo 24, alvo 36, suporte exclusivo a arm64-v8a e sem solicitação da permissão INTERNET.
- apksigner confirmou assinaturas v2 e v3 de desenvolvimento. zipalign passou com -P 16 e alinhamento 4. Os segmentos LOAD das duas bibliotecas nativas indicam 0x4000 no readelf. O teste de integridade do ZIP não encontrou erros.
- A ferramenta aapt antiga recusou a leitura de um atributo required em formato textual nos recursos Vulkan inseridos pelo exportador. O aapt2 atual leu o manifesto e avisou sobre a entrada de ícone temático opcional ausente. O exportador 4.7.2 omite [themed_icon.xml](https://github.com/godotengine/godot/blob/4.7.2-stable/platform/android/export/export_plugin.cpp#L4210) no caminho de APK pré-compilado. O ícone normal existe. Verificar ícone e instalação em aparelho antes de distribuir.
- O editor tentou encerrar um daemon ADB inativo no fim de algumas importações. No Xvfb o driver de Compatibility não aceitou a troca de VSync. As verificações de arquivos e o encerramento final dos testes foram bem-sucedidos.
- A chave de teste local não está no projeto. Não usar esta assinatura em produção. Ainda não há APK de distribuição nem publicação em loja.

## Limites de escopo

- O protótipo tem um vale compacto, quatro casas externas, bosque, ponte, rio, um local funerário, uma NPC comerciante e dois inimigos. O guardião é ficcional e compartilha o rig do jogador. A masmorra, interiores, outras regiões e os demais reinos não estão implementados.
- A silhueta e os materiais ainda precisam de acabamento. Rostos mascarados, mãos, vegetação, orientação da arma, transições de impacto e apoio dos pés são provisórios. A animação de pivôs é calculada em tempo de execução. Faltam rig deformável, clipes de produção, AnimationTree, IK, baking, refinamento de UV e tratamento visual das mortes.
- O sistema inclui cinco definições de itens, dois slots com equipamentos funcionais e inspeção 3D dessas peças. A interface permite favoritos, pilhas, equipamento e consumo. Busca, ordenação avançada, todos os slots, arrastar e soltar, armazém, durabilidade, forja, alquimia, progressão completa e diário não foram entregues.
- Há uma base de combate e percepção simplificada. Faltam combos extensos, golpes carregados, habilidades, categorias de armas, IA coletiva e rotinas civis. A colisão do combate usa distância, arco, altura e uma consulta de oclusão por golpe. Ainda não há varredura da lâmina.
- Os seis perfis controlam a cena atual. Texturas variam pelo viés de mipmap, reflexos usam céu e a opção adaptativa varia só a escala 3D com aviso. Vegetação usa MultiMesh e importação GLB com geração de LOD. Não há streaming entre regiões, solução completa de oclusão, HLOD ou iluminação pré-calculada. Perfis altos requerem validação real.
- Os controles de toque têm duas alturas, escala, transparência e sensibilidade. Falta reposicionamento livre por botão, teste multitoque real, controle físico e validação de áreas seguras. Português brasileiro é o único idioma entregue. A tradução internacional ainda exige extração de textos dinâmicos e revisão das fontes.
