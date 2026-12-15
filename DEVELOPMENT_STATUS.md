# Ashen Requiem 0.1.1 • Situação do desenvolvimento

## Atualização Verdrak

- Verdrak substitui a Serpente no Abismo de Vaelthorn. O encontro continua liberando o acesso ao altar. A animação de morte foi revisada no Blender com a própria malha da versão Android e termina antes da exibição do painel de vitória.
- O dragão usa volumes físicos aproximados ligados ao esqueleto para cabeça, pescoço, tronco, patas, cauda, estrutura das asas e membranas. O raio termina no primeiro impacto com cenário ou jogador e desaparece quando Verdrak morre. O corpo mantém os colisores após a queda.
- A validação no Godot mediu 112 poses da queda na arena. O vértice mais baixo ficou cerca de 3,5 cm acima do piso. O APK 0.1.1 usa a assinatura de teste da versão 0.1.0. A instalação e a taxa de quadros em celular continuam pendentes. As instruções de reprodução estão em [TESTES.md](documentation/TESTES.md).

## Fundação da versão 0.1.0

**Estado em 14 de dezembro de 2026** — campanha curta, jogável do despertar ao epílogo, em versão alfa. A implementação atual concentra as seis regiões em setores compactos. O nível de acabamento, a quantidade de conteúdo e a validação em hardware ainda estão aquém da especificação de produção completa.

## Funcionalidades concluídas nesta versão

- Projeto Godot 4.7.2 com GDScript, arte original gerada pelo Blender 4.3.2 em modo headless, exportação GLB, materiais PBR, texturas, shaders e Git. O pipeline roda no Linux com ferramentas locais e sem serviço de geração pago.
- Três classes e três espaços de personagem. Personalização de porte, rosto, cabelo ou elmo, pele, olhos e cor do manto. Rig com 16 ossos, 24 ações, AnimationTree para os ritmos de locomoção e AnimationPlayer para ações.
- Câmera de terceira pessoa, foco, salto, esquiva, agachamento, colisão, escada com rampa, teclado, mouse, controle e HUD de toque com vários dedos. Combate com vigor, postura, combos, ataque carregado, bloqueio, aparo, riposta, críticos, efeitos e oito magias.
- Seis setores com cenário, testemunhas, inimigos, inscrições, recursos, decisões sobre cinzas, recompensas e chefes com uma segunda fase. Três finais. A jornada principal passa por selos e altares. O mapa permite revisitar santuários desbloqueados.
- Experiência, sete atributos, seis talentos em três ramos, três equipamentos principais, peso, forja, encantamentos, compra, venda, criação de elixir, reputação e diário. Interface em português.
- Música de exploração e chefes, efeitos posicionais e mistura por estado. Neblina, vento, chuva, neve, relâmpagos, variação da luz, fogo e água. Perfil móvel com toque e resolução 3D reduzida. Setores descarregados ao viajar, MultiMesh, LOD de importação, colisões simplificadas, reaproveitamento de partículas e suspensão de IA distante.
- Salvamento local com três espaços, backup, checksum, versão de formato, gravação temporária e preferências separadas. APK ARM64 com assinatura de teste e executáveis x86-64 para Linux e Windows.

## Problemas resolvidos

A exportação inicial perdia cores e tangentes. O gerador passou a triangular polígonos grandes e usar o nó compatível com o exportador. A inspeção das malhas levou à remoção de peças humanas na Serpente, ajustes de capa, revisão do rosto e suavização da iluminação. O teste após viagem revelou leituras da malha de navegação antes da sua atualização. Os setores compactos usam atualização síncrona para evitar esse intervalo. O leitor de salvamentos passou a rejeitar JSON corrompido sem interromper o jogo. A limpeza de materiais, áudio e céu foi revisada após avisos nos primeiros encerramentos.

## Em desenvolvimento e limitações

- As áreas são interligadas por viagem e repetem a estrutura de clareira, selo, portão e arena. A topografia é predominantemente plana. Faltam a dimensão do mundo original, interiores extensos, exploração vertical, rotas alternativas mais longas, eventos e masmorras adicionais.
- Personagens modulares compartilham esqueleto, armadura e parte das animações. O porte muda as proporções da malha base. A modelagem estilizada dos rostos é simples. Não há simulação avançada de tecido, IK de pés, rig facial ou animações próprias para cada ação e espécie. Podem ocorrer interseções e deslizamento dos pés. O catálogo de objetos e equipamentos é parcial.
- Inimigos usam patrulha, percepção, navegação, perseguição, recuo e estados de ataque. As rotinas dos NPCs, a economia e as facções são compactas. Os golpes usam janelas de tempo, setor angular, distância e visibilidade. Não há contato detalhado por osso. O ciclo de iluminação varia a intensidade, sem uma simulação astronômica. A música é sintetizada e não há dublagem.
- O carregamento de setor é síncrono com tela de transição. O renderizador padrão é Compatibility. Forward+ ficou opcional após um travamento no teste de encerramento com Vulkan por software. Ainda faltam validação de consumo de memória, bateria, estabilidade prolongada, testes táteis em vários tamanhos, controle físico e certificação das metas de 30 e 60 FPS.
- Esta máquina não tinha dispositivo Android, KVM, Windows, GPU dedicada ou o utilitário auxiliar game-dev. As assinaturas e a estrutura do APK foram verificadas. A instalação em telefone e a execução no Windows estão pendentes. A chave de teste não é uma chave de publicação.

## Testes e próximos passos

As duas baterias executadas somam 130 verificações automatizadas. Os logs, o método e os limites estão em [TESTES.md](documentation/TESTES.md). Há pranchas de inspeção e capturas da execução em `documentation/inspecao/`.

1. Instalar em aparelhos ARM64 de diferentes GPUs e testar toques simultâneos, retomada, memória, áudio e taxa de quadros. Validar também o executável no Windows.
2. Investigar o encerramento do Forward+ em GPU física, testar redução de draw calls no HUD e nas armaduras, comparar LOD e variar o orçamento de partículas.
3. Diferenciar o traçado das regiões, ampliar o acervo do Blender e refinar esqueletos, poses, anatomia facial e encontros. Fazer testes de equilíbrio com jogadores.
4. Antes de distribuir comercialmente, definir identidade de assinatura, migração de partidas entre versões e revisão das licenças incluídas.
