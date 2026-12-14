# Ashen Requiem • O pacto das cinzas

**Versão 0.1.0 para testes — campanha curta em português.** Seis reis dividiram a Chama Primordial e começaram a cobrar dos súditos as horas de vida que lhes faltavam. A testemunha do pacto desperta em um cemitério de Vaelthorn. Quem vai pagar pela próxima manhã?

## Instalação

**[Baixar APK Android 0.1.0](https://github.com/igorxs499-ops/Projeto1/raw/refs/tags/v0.1.0/android/Ashen-Requiem-0.1.0-arm64.apk)** · [Configuração e verificação para Android](android/README.md)

- **Android ARM64**. O pacote exige Android 7.0 ou superior, arquitetura arm64-v8a e OpenGL ES 3.0 segundo o manifesto. Abra o APK com o instalador de pacotes do Android e siga as permissões do próprio dispositivo. O aplicativo usa uma assinatura de teste e roda na horizontal. Não requer uma conta nem conexão de rede. Compatibilidade e desempenho em aparelhos reais ainda precisam de medição.
- **Windows x86-64**. Extraia o ZIP inteiro e abra `Ashen-Requiem.exe`. O binário é independente e não possui assinatura Authenticode. Foi gerado no Linux e não foi executado em um PC Windows.
- **Linux x86-64**. Extraia o ZIP, abra um terminal na pasta extraída e execute `chmod +x Ashen-Requiem.x86_64` seguido de `./Ashen-Requiem.x86_64`. O padrão é OpenGL. Em uma GPU Vulkan compatível, o perfil opcional usa `./Ashen-Requiem.x86_64 --rendering-method forward_plus`. O mesmo argumento é aceito no Windows. No teste com Vulkan emulado por software, o processo chegou ao jogo e travou ao encerrar. Prefira o padrão até validar em sua GPU.
- **Projeto**. Extraia o código e importe `project.godot` com Godot 4.7.2 padrão. Aguarde o fim da primeira importação e pressione F5. Os GLBs já estão exportados. O Blender só é necessário para editar ou gerar novamente as malhas e os clipes.

## Primeiros passos

1. Selecione **Nova jornada**, escolha um dos três espaços e personalize a testemunha. O Vigia começa com mais defesa, o Errante favorece ataques fortes e o Oráculo usa magia com eficiência.
2. Aproxime-se de Iria, à direita do arco. Use o comando que aparece perto dela. Siga o losango dourado no alto da tela. Ele aponta para o objetivo atual. Há uma inscrição à esquerda do cemitério e uma urna entre as lápides do lado oposto.
3. Encontre o selo regional junto à ruína. Ao atravessar o portão, o guardião despertará. O círculo acima do inimigo antecipa o ataque. Um bloqueio iniciado pouco antes do impacto permite um contra-ataque.
4. Após a vitória, suba os degraus e interaja com o altar ao fundo da arena. No mapa, é possível voltar a regiões já visitadas quando estiver fora de combate.
5. O santuário do início de cada região restaura as barras e reabastece o frasco até três doses. O menu de pausa permite salvar, distribuir pontos, aprender habilidades, forjar, encantar, consultar o mapa e ler inscrições recuperadas.

## Controles

| Ação | Teclado e mouse | Controle padrão Xbox |
| --- | --- | --- |
| Mover e olhar | WASD e mouse | Analógicos |
| Ataque leve em sequência | Botão esquerdo ou K | X |
| Ataque forte | Segurar e soltar H | Segurar e soltar Y |
| Defesa e aparo | Botão direito ou B | LB |
| Esquiva | Espaço | B |
| Focar inimigo | Q ou botão central | R3 |
| Correr | Shift | L3 |
| Saltar | V | Direcional para baixo |
| Agachar | C | Disponível no toque ou teclado |
| Interagir e confirmar | E | A |
| Conjurar e trocar magia | F e T | RB e direcional para a direita |
| Elixir | R | Direcional para cima |
| Inventário | I | Direcional para a esquerda |
| Mapa e diário | M e J | Menu de pausa |
| Menu e retorno | Esc ou Tab | Start e B |

Na tela de toque, arraste à esquerda para mover e à direita para olhar. Leve o direcional ao limite para correr. O círculo grande com a lâmina ataca e o menor acima carrega o golpe forte. As duas setas esquivam, o escudo bloqueia, o losango conjura e as setas cruzadas mudam a magia. O comando de interação surge no centro inferior quando algo está ao alcance. A pausa fica no canto superior direito. A sensibilidade, os volumes, as sombras, o clima e a escala 3D podem ser ajustados em Opções.

## Salvamentos

Os dados ficam em `user://` na pasta do aplicativo. O jogo usa três espaços, arquivos temporários, hash de conteúdo e uma cópia anterior com extensão `.bak`. O progresso é local. Desinstalar pode remover as partidas. A chave privada usada para o APK de teste ficou fora da distribuição. Um APK recompilado com outra assinatura não pode atualizar a instalação existente diretamente.

## Produção

Consulte [o processo de compilação](documentation/BUILD.md), [a situação do desenvolvimento](DEVELOPMENT_STATUS.md) e [o relatório de testes](documentation/TESTES.md). As licenças de Godot e da fonte Cinzel estão em `documentation/`. Modelos, efeitos, texturas e música foram gerados para este projeto por meio dos scripts incluídos.
