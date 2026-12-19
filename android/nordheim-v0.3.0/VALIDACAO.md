# Salfrio 0.3.0 · Validação

## Colisão e equipamento

- 14 entradas passaram com a cápsula do personagem, incluindo o acesso pela lateral do celeiro, as duas entradas do salão e o novo passadiço da casa dos barcos.
- A auditoria gerou 961 volumes estáticos para edifícios e elementos do cenário. A cobertura usa superfícies simplificadas. Os troncos e o relevo conservam suas próprias formas de contato. Gramíneas, brasa, fumaça, tecidos finos e pequenos adereços permanecem elementos visuais.
- O Machado do Vau e o Escudo de Salfrio usam os pivôs da empunhadura. Os testes conferiram caminhada, corrida, ataque, defesa, esquiva e o retorno da guarda. O inventário controla a visibilidade nas mãos.
- Passaram 146 verificações de cenário, integração e regras. Foram inspecionadas as capturas do salão, do equipamento e das passagens.

## Desempenho

Mesmo percurso automatizado de câmera em Linux, renderizador Compatibility, llvmpipe, janela de 800 × 450, dez segundos de medição, resolução e opções iguais dentro de cada perfil. Os totais máximos incluem geometria dos passes de renderização. O tempo é o intervalo entre quadros registrado pelo Godot.

| Perfil | Chamadas máximas | Primitivas máximas | Mediana por quadro (ms) | Pico de memória de vídeo (MiB) |
|---|---:|---:|---:|---:|
| Econômico | 485 → 334 | 440.193 → 347.148 | 132,9 → 133,9 | 194,5 → 190,9 |
| Médio | 938 → 629 | 1.605.251 → 1.086.987 | 508,4 → 567,0 | 195,1 → 191,5 |

O atlas compartilhado, a redução da malha e o agrupamento em 137 lotes reduzem o trabalho de desenho dentro do percurso. Os perfis menores usam distância e níveis de detalhe próprios e evitam sombras de copa a longa distância. A compactação do atlas está disponível para S3TC e ETC2. O tempo mediano aumentou na rodada final em software, apesar da redução de primitivas e chamadas de desenho.

## Chamas e APK

O Blender anima o volume emissivo, a fumaça, a luz da lenha e as brasas durante quatro segundos. O Godot usa 24 amostras renderizadas do ciclo. Os focos do salão, forja, praça e tochas foram posicionados sobre a lenha existente.

O APK de desenvolvimento é 0.3.0 para ARM64, API mínima 24. A estrutura, a assinatura, o alinhamento, os recursos introduzidos e a atividade de abertura foram verificados. A instalação, o desempenho e a temperatura em Android físico ainda precisam de teste.

[Pesquisa e decisões técnicas](https://github.com/igorxs499-ops/Projeto1/blob/nordheim-v0.3.0/research/rendering/SALFRIO-FOGO-E-DESEMPENHO.md)
