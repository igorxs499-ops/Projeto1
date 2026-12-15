extends RefCounted
# Cada entrada associa um local, uma testemunha e um fragmento do juramento.
const ZONES = [
    {"name":"Floresta dos Lamentos","boss":"A Matriarca das Raízes","crown":1,"key":"Semente de vidro","drop":"Seiva de Iri","npc":"Iria, a enxertadora","fog":"658293","light":"ffd29e","accent":"ffb060","weak":0,"point":[-12,4],"foes":[[2,9],[-10,2],[8,-2],[-3,-6]],
    "intro":"A primeira coisa que ela enterrou foi o próprio nome. A última foi a filha.",
    "voice":"Há um espinho de vidro na capela caída, a oeste. Minha mãe me plantou ali no inverno da peste. Quando acordei, o sino já tocava havia cem anos.",
    "ask":"Devolva à terra as cinzas da minha irmã. Os Vigias pagam bem por elas, mas ainda ouço sua voz.",
    "page":"Registro dos enxertos  •  Inverno 63\n\nA rainha ofereceu solo para doze sepulturas. Recebemos treze mudas. A última tem os meus olhos.\n\nSob o selo há uma folha chamuscada. A Matriarca teme o fogo.",
    "reward":"As raízes soltam os mortos. Iria chama cada um pelo nome. Uma passagem se abre rumo a Valdrath."},
    {"name":"Reino de Valdrath","boss":"O Cavaleiro Sem Aurora","crown":0,"key":"Insígnia da muralha","drop":"Sol velado","npc":"Daro, o último vigia","fog":"968587","light":"ffbd84","accent":"ff8262","weak":2,"point":[13,6],"foes":[[0,8],[10,4],[4,-4],[-9,-1],[-2,-7]],
    "intro":"Jurou guardar a porta até amanhecer. Os reis arrancaram a manhã dos céus.",
    "voice":"A insígnia está a leste, além das casas. Eu ia abrir o portão quando chegaram os exilados de Nharok. O capitão me deu outra ordem.",
    "ask":"Estas cinzas são dos exilados. A praça já tem monumentos demais. Leve-os à montanha.",
    "page":"Ata do Cerco das Lanternas\n\nNenhum portão se abre a quem não lançar sombra. Por ordem da coroa, todas as lanternas serão apagadas.\n\nO metal do capitão ainda conduz as tormentas de Nharok.",
    "reward":"O vigia depõe seu juramento. A neve que entra pela muralha cheira a ferro."},
    {"name":"Montanhas de Nharok","boss":"O Rei das Cinzas","crown":2,"key":"Coroa de sal","drop":"Brasa régia","npc":"Maela, ferreira do sal","fog":"abbfcd","light":"dae4ff","accent":"abdaff","weak":1,"point":[-14,-3],"foes":[[-4,11],[5,4],[-9,1],[-12,-6],[8,-7]],
    "intro":"O primeiro rei a pedir vida eterna foi também o primeiro a suplicar pela morte.",
    "voice":"Procure a coroa a noroeste, junto aos cristais. Os reis dividiram a Chama em seis. Cada um guardou sua parte dentro de outra pessoa.",
    "ask":"Minha forja devolve nomes às cinzas. O preço é deixar partir quem você mais deseja reter.",
    "page":"Contrato de Nharok  •  cópia em sal\n\nSe um rei morrer, sua última hora será cobrada de um súdito. Repetir enquanto houver súditos.\n\nQuando o gelo toca o selo, a letra do rei se desfaz.",
    "reward":"O rei vive uma última hora, inteira e sua. A água do degelo corre para o pântano."},
    {"name":"Pântano dos Esquecidos","boss":"O Devorador de Sinos","crown":3,"key":"Badalo de osso","drop":"Voz submersa","npc":"Oren, o barqueiro","fog":"688780","light":"dcdf9f","accent":"94f2cc","weak":4,"point":[12,-4],"foes":[[0,10],[-7,4],[9,2],[13,-6],[-8,-7]],
    "intro":"Em cada aldeia afogada, engoliu um sino. Agora canta com a voz dos que ficaram.",
    "voice":"Siga as flores a nordeste. O badalo de osso abre o cais. Não siga a voz que vem da água. Ela aprende depressa.",
    "ask":"Cinzas boiam aqui. Solte-as e minha barca poderá cruzar o lago pela última vez.",
    "page":"Lista de passageiros\n\nQuarenta lugares, quarenta nomes riscados. Sob a tinta, a mesma assinatura em todas as linhas. A sua.\n\nO Devorador se cala quando a luz alcança seu bronze.",
    "reward":"Quarenta vozes se aquietam. A torre distante responde com uma só badalada."},
    {"name":"Catedral da Chama Extinta","boss":"O Último Guardião da Chama","crown":5,"key":"Vitral de sangue","drop":"Pena votiva","npc":"Len, o arquivista","fog":"79677e","light":"ffbd93","accent":"ffb788","weak":3,"point":[-12,8],"foes":[[4,11],[-10,6],[2,0],[9,-4],[-6,-6]],
    "intro":"Um anjo de ouro vigia o cofre vazio. Cada pena tem o peso de uma vida roubada.",
    "voice":"O vitral fica a oeste. Atrás dele encontrei um sétimo nome no pacto dos reis. É o seu. Você foi a testemunha.",
    "ask":"Posso apagar os nomes do livro dos devedores. As cinzas que carrega são a última cópia.",
    "page":"Liturgia dos Fiadores\n\nSeis soberanos, seis fragmentos e um corpo para guardar a dívida. O corpo despertará sempre que o mundo esquecer.\n\nNa sombra do vitral, as asas perdem o brilho.",
    "reward":"O anjo fecha os olhos. Lá embaixo, o seu nome ecoa pela primeira vez."},
    {"name":"Abismo de Vaelthorn","boss":"Verdrak, o Dragão Esmeralda","crown":4,"key":"Escama do pacto","drop":"Coração primeiro","npc":"A testemunha","fog":"4a5d7c","light":"b3c8ff","accent":"79eaff","weak":5,"point":[13,1],"foes":[[-4,9],[9,4],[-8,0],[12,-4],[5,-8],[-4,-5]],
    "intro":"Verdrak guarda o último fragmento sob as escamas. Seu sopro ilumina o Abismo. Use a pedra como abrigo.",
    "voice":"Veja a escama a leste. Ela se lembra das suas mãos. Você segurou a Chama para que os reis a partissem. Agora pode soltá-la.",
    "ask":"Dê descanso aos meus mortos. Se ao menos três vilas recordarem seus nomes, outra escolha será possível.",
    "page":"Recado sem data\n\nEu pedi aos reis que salvassem minha aldeia. Eles me deram a eternidade e a aldeia morreu todos os dias. Quando eu despertar, por favor, diga-me a verdade.\n\nO eco dos mortos rompe as escamas.",
    "reward":"O último fragmento volta às suas mãos. No altar do Abismo, seis pequenas luzes aguardam sua decisão."}
]
const GIFTS=["+12 de vigor","+8 de dano físico","+20 de mana","+14 de cura por elixir","+15% de poder mágico","+20 de vida"]
const CLASSES=["Vigia","Errante","Oráculo"]
const STATS=["Vitalidade","Força","Destreza","Inteligência","Fé","Resistência","Agilidade"]
const START=[[5,5,3,2,3,5,3],[4,6,5,2,2,3,4],[3,2,3,6,6,3,3]]
const WEAPONS=[
    {"name":"Lâmina da Aurora","power":19,"cost":13,"time":0.59,"reach":2.25,"mass":3,"anim":"Cut","rarity":"Juramentada"},
    {"name":"Machado da Vigília","power":29,"cost":21,"time":0.82,"reach":2.42,"mass":7,"anim":"Rend","rarity":"Raro"},
    {"name":"Báculo do poente","power":15,"cost":10,"time":0.53,"reach":2.57,"mass":2,"anim":"Lunge","rarity":"Arcano"}]
const SPELLS=[
    ["Pira",16,1.1,"ff792f","Fogo em área e queimadura"],
    ["Geada",16,1.2,"83e6ff","Gelo que retarda o alvo"],
    ["Tormenta",21,1.4,"b2abff","Salta para outro inimigo"],
    ["Eclipse",17,1.35,"b482fe","Drena vida"],
    ["Alvorada",19,1.4,"ffe58b","Luz que rompe postura"],
    ["Réquiem",24,2.0,"78dfbc","Onda dos mortos próximos"],
    ["Prece",27,3.0,"a4ffae","Restaura vida"],
    ["Égide",22,4.0,"82caff","Proteção por 8 segundos"]]
const TALENTS=["Fôlego  ·  +20 de vigor","Sangue  ·  +25 de vida","Rito  ·  +25 de mana","Ímpeto  ·  críticos em sequência","Voto  ·  aparo prolongado","Dízimo  ·  feitiços mais fortes"]
const ENDINGS=[
    ["A última luz","Você abre as mãos. Pela primeira vez em séculos, a noite termina sem pedir uma vida em troca. Iria envelhece. No inverno, uma criança nasce sem nenhuma lembrança dos mortos."],
    ["O sétimo trono","A Chama cabe perfeitamente no espaço onde ficava seu coração. Os sinos voltam a tocar. Muito longe daqui, alguém desperta em um santuário e não consegue lembrar o próprio nome."],
    ["Mil pequenas manhãs","As aldeias respondem, uma a uma. Não há mais trono para a Chama. Ao redor de cada mesa, uma vela se acende. Quando a sua se apaga, outra mão estende um pavio."]]
