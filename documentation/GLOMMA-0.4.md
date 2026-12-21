# Salfrio 0.4.0 · O Glomma

O cais se abre para o trecho de 6,8 km do baixo Glomma adaptado a Midgard. A passagem central permite iniciar uma viagem de câmera. A ação principal do jogo fica suspensa durante o passeio. Arraste para girar a visão, use os saltos de 500 m ou toque em **Voltar ao cais** para retomar a campanha no mesmo lugar.

![Rio no renderizador Mobile](capturas/glomma-0.4.jpg)

## Verificação

Rodaram 160 verificações no Godot 4.7.2, com 33 de regras e persistência, 38 de integração e 89 de cenário. O percurso até o cais usa a cápsula do jogador. A automação confirma acesso ao rio, pausa, avanço, recuo, final, reinício, ajustes dos seis perfis e recuperação da câmera e da posição. A inspeção visual incluiu o cais, os cascos dos barcos e as curvas do canal em Mobile e Compatibility. Duas imagens do renderizador Mobile com câmera parada e água em movimento mostraram mudança de pixels na superfície.

## Desempenho no cais

Medição local no Linux com renderização por software, Mesa llvmpipe, Compatibility e janela de 800 × 450. Foram comparados o código da versão 0.3.0 e a integração 0.4.0 nas mesmas quatro vistas. Cada rodada inclui 48 quadros de aquecimento e 80 amostras válidas, com a simulação do personagem suspensa e a câmera em posições pré-definidas. O intervalo medido vai da atualização da câmera ao sinal de conclusão do desenho de cada quadro no Godot.

| Perfil e versão | Mediana (ms) | P95 (ms) | Pico de primitivas | Pico de chamadas | Memória de vídeo (MiB) |
|---|---:|---:|---:|---:|---:|
| Econômico 0.3 | 101,3 | 255,7 | 366.870 | 350 | 190,1 |
| Econômico 0.4 | 91,1 | 247,6 | 319.532 | 358 | 187,4 |
| Médio 0.3 | 254,7 | 901,3 | 1.159.553 | 717 | 190,8 |
| Médio 0.4 | 215,1 | 828,0 | 995.367 | 723 | 188,1 |

O pico de chamadas aumentou em oito no Econômico e seis no Médio. Os dois perfis consumiram menos memória de vídeo e apresentaram menor mediana e P95 de tempo de quadro neste ensaio. A variação entre quadros continua alta no servidor. O Galaxy A36 e outros aparelhos físicos ainda precisam do ensaio de 30 minutos para medir FPS, estabilidade térmica e consumo.

Para repetir, rode a versão correspondente do projeto com o mesmo arquivo `tests/cais.gd`. Use o número 0 para Econômico e 2 para Médio.

```sh
godot --resolution 800x450 --rendering-method gl_compatibility --audio-driver Dummy -s tests/cais.gd -- --profile=2
```

[Referências e construção do modelo](../research/rendering/GLOMMA.md)

## APK de desenvolvimento

Pacote org.nordheim.mare, versão 0.4.0, código 4, ARM64, API mínima 24. O APK usa o mesmo certificado de desenvolvimento da versão 0.3. O exportador Godot transferiu o conteúdo do ícone temático para icon.xml e deixou uma referência redundante no índice de recursos. Para esta entrega, a cópia do XML do template foi incluída também no caminho original res/mipmap-anydpi-v26/themed_icon.xml antes de realinhar e assinar o APK. As verificações do manifesto, dos arquivos do jogo, da assinatura, da ausência de permissão de internet e do alinhamento de 16 KiB passaram.

## Correção 0.4.1

A ondulação foi separada da cor difusa, com dois campos cruzados de inclinação. O reflexo usa o panorama HDR da cena e cresce em ângulos rasantes. A profundidade controla a visibilidade do sedimento. A superfície continua opaca, com as opções Estática, Corrente e Ondas.

![Glomma 0.4.1 no renderizador Mobile](capturas/glomma-0.4.1.jpg)

A inspeção comparou quatro câmeras fixas no cais, no raso e no rio. No Mobile, dois quadros da mesma câmera separados por cerca de 0,7 s mostraram mudanças na área da água. A renderização passou em Mobile e Compatibility. As 160 verificações automatizadas passaram. O APK ARM64 foi verificado com API mínima 24, versão 0.4.1 e certificado de desenvolvimento da versão anterior.

Mesmo percurso original do cais em Compatibility, Linux e llvmpipe, com uma nova medição das duas versões nesta sessão. Os picos de chamadas e de primitivas ficaram iguais em cada perfil.

| Perfil | Mediana 0.4.0 → 0.4.1 (ms) | P95 0.4.0 → 0.4.1 (ms) | Memória de vídeo 0.4.0 → 0.4.1 (MiB) |
|---|---:|---:|---:|
| Econômico | 42,4 → 41,2 | 112,9 → 104,3 | 187,4 → 187,7 |
| Médio | 96,5 → 93,4 | 368,3 → 377,5 | 188,1 → 188,4 |

A mediana caiu nos dois perfis. O P95 do Médio subiu 2,5%. FPS, temperatura e estabilidade em Android físico seguem pendentes.
