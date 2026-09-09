extends Node2D

var atlas = preload("res://textury/prostredi/podrost/podrosty1.png")
@onready var area: Area2D = $Area2D
@onready var label: Label = $Label
@onready var sprite: Sprite2D = $Sprite2D
var textura_key: String
var lokace: String = ""
var start_index
var end_index

var textury = {
	"parez1": Rect2(0, 0, 32, 32), 
	"parez2": Rect2(32, 0, 32, 32), 
	"parez3": Rect2(64, 0, 32, 32), 
	"parez4": Rect2(96, 0, 32, 32), 
	"parez5": Rect2(128, 0, 32, 32), 
	"parez6": Rect2(160, 0, 32, 32), 
	"boruvkyBez": Rect2(0, 32, 32, 32), 
	"boruvkyS": Rect2(32, 32, 32, 32), 
	"ostruzinyBez": Rect2(64, 32, 32, 32), 
	"ostruzinyS": Rect2(96, 32, 32, 32), 
	"sipkyBez": Rect2(128, 32, 32, 32), 
	"sipkyS": Rect2(160, 32, 32, 32), 
	"rostlina1": Rect2(0, 64, 32, 32), 
	"rostlina2": Rect2(32, 64, 32, 32), 
	"rostlina3": Rect2(64, 64, 32, 32), 
	"rostlina4": Rect2(96, 64, 32, 32), 
	"rostlina5": Rect2(128, 64, 32, 32), 
	"rostlina6": Rect2(160, 64, 32, 32), 
	"kamen1": Rect2(0, 96, 32, 32), 
	"kamen2": Rect2(32, 96, 32, 32), 
	"kamen3": Rect2(64, 96, 32, 32), 
	"kamen4": Rect2(96, 96, 32, 32), 
	"kamen5": Rect2(128, 96, 32, 32), 
	"kamen6": Rect2(160, 96, 32, 32), 
	"bazina1": Rect2(0, 128, 32, 32), 
	"bazina2": Rect2(32, 128, 32, 32), 
	"leknin": Rect2(64, 128, 32, 32), 
	"bazina4": Rect2(96, 128, 32, 32), 
	"bazina5": Rect2(128, 128, 32, 32), 
	"louka1": Rect2(0, 160, 32, 32), 
	"louka2": Rect2(32, 160, 32, 32), 
	"louka3": Rect2(64, 160, 32, 32), 
	"louka4": Rect2(96, 160, 32, 32), 
	"louka5": Rect2(128, 160, 32, 32), }
var jmenaPodrostu = {
	"parez1": "Pařez", 
	"parez2": "Pařez", 
	"parez3": "Pařez", 
	"parez4": "Pařez", 
	"parez5": "Pařez", 
	"parez6": "Pařez", 
	"boruvkyBez": "Borůvky (bez plodů)", 
	"boruvkyS": "Borůvky", 
	"ostruzinyBez": "Ostružiny (bez plodů)", 
	"ostruzinyS": "Ostružiny", 
	"sipkyBez": "Šípky (bez plodů)", 
	"sipkyS": "Šípky", 
	"rostlina1": "Kapradina", 
	"rostlina2": "Konvalinka", 
	"rostlina3": "Rostlina", 
	"rostlina4": "Vraní oko", 
	"rostlina5": "Keř", 
	"rostlina6": "Rostlina", 
	"kamen1": "Kámen", 
	"kamen2": "Kámen", 
	"kamen3": "Kámen", 
	"kamen4": "Kámen", 
	"kamen5": "Kámen", 
	"kamen6": "Kámen", 
	"bazina1": "Orobinec", 
	"bazina2": "Lopuch", 
	"bazina3": " ", 
	"bazina4": "Tráva", 
	"bazina5": "Tráva", 
	"louka1": "Krtičina", 
	"louka2": "Květina", 
	"louka3": "Tráva", 
	"louka4": "Tráva", 
	"louka5": "Květina"}

func getTexturaPodrostu(jmeno: String) -> AtlasTexture:
	var tex = AtlasTexture.new()
	tex.atlas = atlas
	tex.region = textury[jmeno]
	return tex

func _ready():
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	label.visible = false
	var keys = textury.keys()
	var dostupne: Array = []
	if lokace == "les":
		for key in keys:
			if not key.begins_with("bazina") and not key.begins_with("leknin") and not key.begins_with("louka"):
				dostupne.append(key)
	elif lokace == "bazina":
		for key in keys:
			if key.begins_with("bazina"):
				dostupne.append(key)
	elif lokace == "nepruchodne":
		for key in keys:
			if key.begins_with("leknin"):
				dostupne.append(key)
	elif lokace == "louka":
		for key in keys:
			if key.begins_with("louka") or key.begins_with("rostlina"):
				dostupne.append(key)
	else:
		print("⚠️ Neznámá lokace:", lokace)
		return

	if dostupne.is_empty():
		print("⚠️ Žádné textury pro lokaci:", lokace)
		return
	var nahodne_jmeno = dostupne[randi() % dostupne.size()]

	sprite.texture = getTexturaPodrostu(nahodne_jmeno)
	sprite.scale = Vector2(0.8 + randf() * 0.4, 0.8 + randf() * 0.4)
	label.text = jmenaPodrostu.get(nahodne_jmeno, "Neznámý podrost")

func init(key: String):
	textura_key = key
	sprite.texture = getTexturaPodrostu(key)
	label.text = jmenaPodrostu.get(key, "Neznámý podrost")

func _on_body_entered(body):
	if body.is_in_group("player"):
		label.visible = true

func _on_body_exited(body):
	if body.is_in_group("player"):
		label.visible = false
