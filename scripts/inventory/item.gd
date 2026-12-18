class_name ItemSpec
extends Resource

enum Rarity { COMUM, INCOMUM, RARO, EPICO, LENDARIO, MITICO, DIVINO }
@export var code: String
@export var title: String
@export_multiline var story: String
@export var category: String
@export var rarity: Rarity
@export var grams: int
@export var price: int
@export var max_stack: int = 1
@export var slot: String
@export var attack: int
@export var defense: int
@export var healing: int
@export var model: PackedScene
