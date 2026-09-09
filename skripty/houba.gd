extends Node2D

var atlas = preload("res://textury/prostredi/houby/hubky.png")
@onready var area: Area2D = $Area2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label
var textura_key: String
var lokace: String = ""
var start_index
var end_index
signal hrac_vstoupil(houba)
signal hrac_odesel(houba)
var JmenoHouby: String


var textury = {
	"hnedohubka1": Rect2(0, 0, 16, 16), 
	"hnedohubka2": Rect2(16, 0, 16, 16), 
	"hnedohubka3": Rect2(32, 0, 16, 16), 
	"hnedohubka4": Rect2(48, 0, 16, 16), 
	"hnedohubka5": Rect2(64, 0, 16, 16), 
	"hnedohubka6": Rect2(80, 0, 16, 16), 
	"hnedohubka7": Rect2(96, 0, 16, 16), 
	"hnedohubka8": Rect2(112, 0, 16, 16), 
	"hnedohubka9": Rect2(128, 0, 16, 16), 
	"hnedohubka10": Rect2(144, 0, 16, 16), 
	"muchoC1": Rect2(0, 16, 16, 16), 
	"muchoC2": Rect2(16, 16, 16, 16), 
	"muchoC3": Rect2(32, 16, 16, 16), 
	"muchoZ1": Rect2(48, 16, 16, 16), 
	"muchoZ2": Rect2(64, 16, 16, 16), 
	"muchoZ3": Rect2(80, 16, 16, 16), 
	"muchoS1": Rect2(96, 16, 16, 16), 
	"muchoS2": Rect2(112, 16, 16, 16), 
	"muchoS3": Rect2(128, 16, 16, 16), 
	"vlak": Rect2(144, 16, 16, 16), 
	"krasno1": Rect2(0, 32, 16, 16), 
	"krasno2": Rect2(16, 32, 16, 16), 
	"krasno3": Rect2(32, 32, 16, 16), 
	"klouz1": Rect2(48, 32, 16, 16), 
	"klouz2": Rect2(64, 32, 16, 16), 
	"klouz3": Rect2(80, 32, 16, 16), 
	"holub1": Rect2(96, 32, 16, 16), 
	"holub2": Rect2(112, 32, 16, 16), 
	"holub3": Rect2(128, 32, 16, 16), 
	"krist": Rect2(144, 32, 16, 16), 
	"pych1": Rect2(0, 48, 16, 16), 
	"pych2": Rect2(16, 48, 16, 16), 
	"pych3": Rect2(32, 48, 16, 16), 
	"bed1": Rect2(48, 48, 16, 16), 
	"bed2": Rect2(64, 48, 16, 16), 
	"bed3": Rect2(80, 48, 16, 16), 
	"smrz1": Rect2(96, 48, 16, 16), 
	"smrz2": Rect2(112, 48, 16, 16), 
	"smrz3": Rect2(128, 48, 16, 16), 
	"kral": Rect2(144, 48, 16, 16), 
	"krem1": Rect2(0, 64, 16, 16), 
	"krem2": Rect2(16, 64, 16, 16), 
	"krem3": Rect2(32, 64, 16, 16), 
	"koz1": Rect2(48, 64, 16, 16), 
	"koz2": Rect2(64, 64, 16, 16), 
	"koz3": Rect2(80, 64, 16, 16), 
	"muchoT1": Rect2(96, 64, 16, 16), 
	"muchoT2": Rect2(112, 64, 16, 16), 
	"muchoT3": Rect2(128, 64, 16, 16), 
	"obal": Rect2(144, 64, 16, 16), 
	"lak1": Rect2(0, 80, 16, 16), 
	"lak2": Rect2(16, 80, 16, 16), 
	"lak3": Rect2(32, 80, 16, 16), 
	"str1": Rect2(48, 80, 16, 16), 
	"str2": Rect2(64, 80, 16, 16), 
	"str3": Rect2(80, 80, 16, 16), 
	"muchoJ1": Rect2(96, 80, 16, 16), 
	"muchoJ2": Rect2(112, 80, 16, 16), 
	"muchoJ3": Rect2(128, 80, 16, 16), 
	"ryb": Rect2(144, 80, 16, 16), 
	"lis1": Rect2(0, 96, 16, 16), 
	"lis2": Rect2(16, 96, 16, 16), 
	"lis3": Rect2(32, 96, 16, 16), 
	"kot1": Rect2(48, 96, 16, 16), 
	"kot2": Rect2(64, 96, 16, 16), 
	"kot3": Rect2(80, 96, 16, 16), 
	"bor1": Rect2(96, 96, 16, 16), 
	"bor2": Rect2(112, 96, 16, 16), 
	"bor3": Rect2(128, 96, 16, 16), 
	"uch": Rect2(144, 96, 16, 16), 
}

var jmenaHubek = {
	"muchoC1": "Muchomůrka červená", 
	"muchoC2": "Muchomůrka červená", 
	"muchoC3": "Muchomůrka červená", 
	"muchoZ1": "Muchomůrka zelená", 
	"muchoZ2": "Muchomůrka zelená", 
	"muchoZ3": "Muchomůrka zelená", 
	"muchoS1": "Muchomůrka šedivka", 
	"muchoS2": "Muchomůrka šedivka", 
	"muchoS3": "Muchomůrka šedivka", 
	"krasno1": "Krásnorůžek lepkavý", 
	"krasno2": "Krásnorůžek lepkavý", 
	"krasno3": "Krásnorůžek lepkavý", 
	"vlak": "Vláknice začervenalá", 
	"klouz1": "Klouzek sličný", 
	"klouz2": "Klouzek sličný", 
	"klouz3": "Klouzek sličný", 
	"holub1": "Holubinka mandlová", 
	"holub2": "Holubinka mandlová", 
	"holub3": "Holubinka mandlová", 
	"krist": "Hřib kříšť", 
	"pych1": "Pýchavka obrovská", 
	"pych2": "Pýchavka obrovská", 
	"pych3": "Pýchavka obrovská", 
	"bed1": "Bedla vysoká", 
	"bed2": "Bedla vysoká", 
	"bed3": "Bedla vysoká", 
	"smrz1": "Smrž obecný", 
	"smrz2": "Smrž obecný", 
	"smrz3": "Smrž obecný", 
	"kral": "Hřib královský", 
	"krem1": "Křemenáč březový", 
	"krem2": "Křemenáč březový", 
	"krem3": "Křemenáč březový", 
	"koz1": "Kozák březový", 
	"koz2": "Kozák březový", 
	"koz3": "Kozák březový", 
	"muchoT1": "Muchomůrka tygrovaná", 
	"muchoT2": "Muchomůrka tygrovaná", 
	"muchoT3": "Muchomůrka tygrovaná", 
	"obal": "Obal od sušenky", 
	"lak1": "Lakovka ametystová", 
	"lak2": "Lakovka ametystová", 
	"lak3": "Lakovka ametystová", 
	"str1": "Stroček trubkovitý", 
	"str2": "Stroček trubkovitý", 
	"str3": "Stroček trubkovitý", 
	"muchoJ1": "Můchomůrka jízlivá", 
	"muchoJ2": "Můchomůrka jízlivá", 
	"muchoJ3": "Můchomůrka jízlivá", 
	"ryb": "Fiďova ztracená rybička", 
	"lis1": "Liška obecná", 
	"lis2": "Liška obecná", 
	"lis3": "Liška obecná", 
	"kot1": "Kotrč kadeřavý", 
	"kot2": "Kotrč kadeřavý", 
	"kot3": "Kotrč kadeřavý", 
	"bor1": "Hřib borový", 
	"bor2": "Hřib borový", 
	"bor3": "Hřib borový", 
	"uch": "Ucháč obecný"
}

var randomHnedoHubky: Array = [
	"Hřib hnědý", 
	"Hřib žlutomasý", 
	"Hřib smrkový", 
	"Hřib žluč", 
	"Hřib kovář", 
	"Čechratice černohuňatá", 
]

func getTexturaHubky(jmeno: String) -> AtlasTexture:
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
	if lokace == "lesniHubky":
		for key in keys:
			if key.begins_with("muchoC") or key.begins_with("hnedohubka") or key.begins_with("muchoZ") or key.begins_with("muchoS") or key.begins_with("krasno") or key.begins_with("vlak") or key.begins_with("klouz") or key.begins_with("holub") or key.begins_with("krist") or key.begins_with("kral") or key.begins_with("obal"):
				dostupne.append(key)
	elif lokace == "bazineHubky":
		for key in keys:
			if key.begins_with("muchoJ") or key.begins_with("lak") or key.begins_with("str"):
				dostupne.append(key)
	elif lokace == "brezoveHubky":
		for key in keys:
			if key.begins_with("krem") or key.begins_with("koz") or key.begins_with("muchoT") or key.begins_with("ryb"):
				dostupne.append(key)
	elif lokace == "lucniHubky":
		for key in keys:
			if key.begins_with("pych") or key.begins_with("smrz") or key.begins_with("bed"):
				dostupne.append(key)
	elif lokace == "boroveHubky":
		for key in keys:
			if key.begins_with("lis") or key.begins_with("kot") or key.begins_with("bor") or key.begins_with("uch"):
				dostupne.append(key)
	else:
		print("⚠️ Neznámá lokace:", lokace)
		return

	if dostupne.is_empty():
		print("⚠️ Žádné textury pro lokaci:", lokace)
		return
	var nahodne_jmeno = dostupne[randi() % dostupne.size()]

	sprite.texture = getTexturaHubky(nahodne_jmeno)
	sprite.scale = Vector2(0.8 + randf() * 0.4, 0.8 + randf() * 0.4)
	JmenoHouby = prirazeniJmena(nahodne_jmeno)

func prirazeniJmena(name) -> String:
	var Jmeno: String

	if name.begins_with("hnedohubka"):
		Jmeno = randomHnedoHubky[randi_range(0, 5)]
		return Jmeno
	else:
		Jmeno = jmenaHubek.get(name, "Neznámá houba")
		return Jmeno
	return ""

func init(key: String):
	textura_key = key
	sprite.texture = getTexturaHubky(key)
	label.text = "Sebrat houbu [ ]"

func _on_body_entered(body):
	if body.name == "natka":
		emit_signal("hrac_vstoupil", self)
		label.visible = true
		label.text = "Sebrat houbu [ ]"

func _on_body_exited(body):
	if body.name == "natka":
		emit_signal("hrac_odesel", self)
		label.visible = false
