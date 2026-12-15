# Relatório de testes • Ashen Requiem

## Versão 0.1.1 — Verdrak

- `godot --headless --script tests/verdrak_collision.gd` executa 16 verificações. Inclui contato do raio com o piso, parede bloqueando o dano, acerto sem cobertura e interrupção do raio na morte. A malha deformada no Godot foi medida em 112 amostras. A menor altura foi 0,0347 m e a do último quadro amostrado foi 0,0353 m acima do piso. O teste também confirma a exibição do painel de vitória após a animação.
- Os duelos da campanha foram repetidos com as entradas usuais de movimento, combate e magia. O percurso final derrota Verdrak e chega ao altar.
- O APK `com.vaelthorn.ashenrequiem` versão 0.1.1, código 2, foi exportado para ARM64 com a assinatura de teste da 0.1.0. `apksigner`, `zipalign` e `unzip` verificaram o arquivo. A instalação e o desempenho em celular permanecem sem medição.

## Versão 0.1.0

**Resultado do pacote entregue** — 96 verificações de integração e 34 de movimento, interação e combate passaram na rodada final. A validação foi automatizada no Godot em Linux. A campanha não passou por uma sessão completa de teste humano. As verificações não garantem ausência de falhas.

| Área | Evidência | Limite |
| --- | --- | --- |
| Blender e exportação | Dois .blend empacotados, 34 malhas ambientais, 18 malhas de personagem e acessórios, 24 ações. Foram validados índices, atributos, UVs, pesos e imagens. Há pranchas frontais e posteriores. | Os números são de malhas e ações, não de personagens únicos. |
| Integração | 96 verificações, sem falha. Criação, deslocamento, piso, barreiras, navegação, visão, dano, aparo, esquiva, mana, elixir, oito magias, inventário, progressão, decisões, selos, fases, vitória, três finais, morte e recuperação de um arquivo corrompido. | Usa posicionamento controlado e dano injetado para testar mudanças de estado. |
| Comandos e duelos | 34 verificações, sem falha. Eventos de toque simultâneos, comando de gamepad, inimigo comum, selos, seis passagens, seis duelos com a IA, troca de fase e escadarias. | A automação posiciona o personagem entre casos. Nos duelos usa entradas de movimento, magia, defesa e ataque sem alterar a vida dos adversários. Não mede a dificuldade para uma pessoa. |
| Interface e renderização | Capturas de menu, criação, prólogo, exploração, inventário, mapa e arenas em framebuffer virtual com Mesa. O teste visual incluiu 1280 × 720 e 1120 × 550. | O servidor X virtual não ofereceu ajuste de V-Sync. A sessão usou áudio Dummy, sem avaliação auditiva em alto-falantes. |
| Linux x86-64 | O executável final carregou o menu, 24 clipes e cinco inimigos na floresta. Iniciou e encerrou com código 0 em OpenGL e passou pelo teste de inicialização headless. | O teste alternativo em Vulkan por software renderizou a floresta, mas o processo do executável não terminou no prazo. A versão entregue inicia em OpenGL. |
| Windows x86-64 | Exportação com modelo oficial e conferência de formato PE32+ GUI. | Não executado em Windows. |
| Android | APK de teste arm64-v8a. Manifesto com mínimo API 24, alvo 36, OpenGL ES 3.0, orientação horizontal. Verificação criptográfica v2 e v3, ZIP íntegro e zipalign com página de 16 KB. As duas cenas importadas, 33 texturas ETC2, 35 áudios e os scripts compilados estão presentes. | O editor não encontrou um servidor ADB ativo. Nenhum telefone ou emulador foi usado. Não atesta instalação, inicialização, compatibilidade de todas as bibliotecas nem desempenho em celular. |

## Desempenho

Em um framebuffer X virtual com renderização por CPU Mesa llvmpipe, a janela de 960 × 540 com escala 3D de 80%, perfil equilibrado e HUD de toque apresentou **5,65 FPS** em média em uma amostra de 24 quadros após cinco quadros de aquecimento. A mediana foi 176,2 ms e o percentil 95 ficou em 199,5 ms. A amostra serve apenas para esta máquina sem GPU dedicada. Não foi possível medir as metas de PC ou Android em hardware representativo. O HUD e os personagens modulares são alvos de otimização.

## Reprodução

- Execute `bash tools/build.sh` para refazer a importação e as duas suítes. Os testes usam perfis isolados.
- Execute `godot --audio-driver Dummy --resolution 960x540 --script tests/frames.gd` numa sessão gráfica para repetir a amostra.
- Execute `./Ashen-Requiem.x86_64 -- --check-startup` na pasta de distribuição Linux para verificar a abertura e a saída sem gravar uma jornada.
- Os arquivos em `documentation/testes/` contêm os resultados brutos. `documentation/assets-verified.json` registra nomes e hashes dos modelos. A reprodução dos duelos pode variar em duração por causa da IA e dos críticos.
