class_name Crossing
extends RefCounted

const STAGES := ["Fale com Yrsa, a barqueira","Derrote o Guardião do Vau","Devolva a voz a Yrsa","A travessia foi restaurada"]
const DIALOG := [
	"O rio congelou no dia em que meu irmão sumiu. Agora ouço a voz dele dentro de uma pedra, no bosque, além do portão norte. Pode trazê-la de volta?",
	"O guardião carrega a pedra. Espere o braço dele subir, apare o golpe e contra-ataque. Uma raiz de inverno pode salvar sua vida.",
	"Reconheço essa canção. Ele a cantava para marcar o ritmo dos remos. Deixe a pedra comigo. Já posso levar os viajantes pelo rio.",
	"Hoje o rio voltou a correr. Enquanto minha balsa navegar, você terá passagem livre em Salfrio."
]
var stage := 0
var loot: Array = []
var dead: Array = []

func goal() -> String:
	return STAGES[stage]

func talk(bag: Bag) -> bool:
	if stage == 0:
		stage = 1
	elif stage == 2:
		if not bag.transact([["deliver",bag.first("voice")],["add","ore",4]]):
			return false
		stage = 3
	return true

func defeat(id: int, bag: Bag) -> bool:
	if id in dead:
		return false
	if id == 1:
		if not bag.transact([["add","voice"]]):
			return false
		stage = 2
	dead.append(id)
	return true
