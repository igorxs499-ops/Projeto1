# Salfrio 0.2.0

A região jogável usa o vilarejo de 13 edifícios de Salfrio, com praça, salão, cais e rampa de embarque, hortas, oficinas, currais, encosta e bosque ao norte. A missão **O voto do barqueiro** começa perto do porto. Fale com Yrsa, siga para o portão norte, enfrente o vigia e o guardião e retorne com a pedra. O cais e as portas podem ser percorridos a pé.

## Arte e interação

- A cena Blender tem 4.472 touceiras de gramíneas, 92 arbustos e 129 pinheiros das 20 variantes da biblioteca. Os arquivos separados têm seis gramíneas e seis arbustos, cada um com uma malha detalhada e uma versão de jogo. Os três arquivos contêm suas texturas incorporadas.
- A terra foi esculpida em escala métrica e usa mapas fotográficos PC/Android. A implantação combina distâncias de caminhos, área úmida, exclusão de edifícios e variação de densidade. O arquivo de implantação é reproduzível entre execuções.
- As botas imprimem a sola de maneira alternada quando o personagem está apoiado e em movimento. O pisoteio escurece e compacta a superfície, derruba a grama e abaixa o terreno visualmente nos setores de malha fina, até cerca de sete centímetros. A colisão mantém o relevo de resolução de um metro. As marcas valem pela sessão e desaparecem ao carregar um save.
- Saves anteriores preservam missão, itens e estado dos inimigos. Ao carregá-los, o personagem reaparece perto do cais para evitar que uma posição do mapa antigo o coloque dentro de uma construção.

## Verificação

| Área | Resultado |
|---|---|
| Blender 4.3.2 | Reabertura dos três `.blend`, contagem de modelos e verificação de texturas incorporadas. Inspeção dos renders de catálogo e do vilarejo. |
| Godot 4.7.2 | 33 testes de regras e 24 verificações de integração passaram. Entre elas estão toque e caminhada, pegadas, rampa do cais, coleta, comércio, inventário, combate, missão e salvamento. |
| Renderização | Capturas com Compatibility em Linux e execução do percurso automatizado no renderizador Mobile com Vulkan por software. |
| APK | Build de desenvolvimento `org.nordheim.mare` 0.2.0, ABI arm64-v8a, API mínima 24 e alvo 36. Arquivo, alinhamento, assinatura v2/v3, componentes da fase e ausência de permissão de internet verificados. |
| Android físico | Nenhum aparelho apareceu na lista do ADB. Instalação, interação tátil no aparelho, estabilidade térmica e FPS no Galaxy A36 aguardam teste em hardware. |

No percurso de sete segundos a 800 × 450, no perfil Econômico, o máximo reportado pelo Godot caiu de 639.629 para 439.731 primitivas após o ajuste de LOD. O pico de memória de vídeo reportada passou de 332 para 240 MiB após reduzir as texturas de pinheiro e ajustar o LOD. As duas amostras tiveram nove e dez quadros respectivamente, no llvmpipe. A primeira rodada também competiu com outras tarefas de renderização. Esses números descrevem o percurso no renderizador por software. O hardware Android continua sem medição.

[Referências de vegetação, solo e otimização](../research/environments/SALFRIO-VEGETACAO.md)
