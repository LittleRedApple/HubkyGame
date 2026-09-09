extends Node2D

@onready var layer0: TileMapLayer = $TileMap / Layer0
@onready var layer1: TileMapLayer = $TileMap / Layer1
@onready var imo: TileMap = $imovables1

var Houba = preload("res://sceny/houby/Houba.tscn") as PackedScene
var Podrost = preload("res://sceny/podrost.tscn") as PackedScene
var strom_scena = preload("res://sceny/stromy/strom.tscn")


func spawn_stromy_z_tilemapy():
	var bunkySBiomem = layer1.get_used_cells()
	var obsazene_bunky = []

	for bunka in bunkySBiomem:
		var tile_data: = layer1.get_cell_tile_data(bunka)
		if tile_data == null:
			continue


		var typ_stromu = ""

		if tile_data.get_custom_data("SpawnSmrku"):
			typ_stromu = "smrk"
			spawn(typ_stromu, bunka, obsazene_bunky)
		elif tile_data.get_custom_data("SpawnBrizy"):
			typ_stromu = "briza"
			spawn(typ_stromu, bunka, obsazene_bunky)
		elif tile_data.get_custom_data("SpawnListnacu"):
			typ_stromu = "dub"
			spawn(typ_stromu, bunka, obsazene_bunky)
		elif tile_data.get_custom_data("SpawnBorovice"):
			typ_stromu = "borovice"
			spawn(typ_stromu, bunka, obsazene_bunky)
		elif tile_data.get_custom_data("SpawnLouka"):
			typ_stromu = "louka"
			spawn(typ_stromu, bunka, obsazene_bunky)

func spawn(druh, lokace, obsazenost):
	var prilis_blizko = false
	for i in obsazenost:
		if lokace.distance_to(i) <= 2:
			prilis_blizko = true
			break
		if prilis_blizko:
			continue

	if randf() <= 0.6 and prilis_blizko == false:
		var inst = strom_scena.instantiate()
		inst.typ_stromu = druh

		inst.position = layer1.map_to_local(lokace)
		add_child(inst)

		obsazenost.append(lokace)

func spawn_podrost():
	var rozsahMapy = layer0.get_used_cells()
	var vybraneBunky = []
	var pocitadlo = 0

	var les_bunky = []
	var bazina_bunky = []
	var nepruchodne_bunky = []
	var louka_bunky = []

	for bunka in rozsahMapy:
		var tile_data = layer0.get_cell_tile_data(bunka)
		if tile_data == null:
			continue

		if tile_data.get_custom_data("les"):
			les_bunky.append(bunka)
		elif tile_data.get_custom_data("bazina"):
			bazina_bunky.append(bunka)
		elif tile_data.get_custom_data("nepruchodne"):
			nepruchodne_bunky.append(bunka)
		elif tile_data.get_custom_data("louka"):
			louka_bunky.append(bunka)


	var celkem_les = les_bunky.size()
	var celkem_bazina = bazina_bunky.size()
	var celkem_nepruchodne = nepruchodne_bunky.size()
	var celkem_louka = louka_bunky.size()

	var celkem = 350



	var les_podil = float(celkem_les)
	var bazina_podil = float(celkem_bazina)
	var louka_podil = float(celkem_louka)
	var nepruchodne_podil = float(celkem_nepruchodne)

	var soucet = les_podil + bazina_podil + louka_podil + nepruchodne_podil
	var les_pocet = int(celkem * (les_podil / soucet))
	var bazina_pocet = int(celkem * (bazina_podil / soucet))
	var louka_pocet = int(celkem * (louka_podil / soucet))
	var nepruchodne_pocet = int(celkem * (nepruchodne_podil / soucet))


	if celkem_bazina < celkem_les:
		var nasobic = celkem_les / max(celkem_bazina, 1)
		bazina_pocet = int(bazina_pocet * nasobic)


	for i in range(les_pocet):
		var nahodnaBunka = les_bunky[randi() % celkem_les]
		if _spawn_podrost_na_bunce(nahodnaBunka, "les", vybraneBunky):
			pocitadlo += 1


	for i in range(bazina_pocet):
		var nahodnaBunka = bazina_bunky[randi() % celkem_bazina]
		if _spawn_podrost_na_bunce(nahodnaBunka, "bazina", vybraneBunky):
			pocitadlo += 1

	for i in range(louka_pocet):
		var nahodnaBunka = louka_bunky[randi() % celkem_louka]
		if _spawn_podrost_na_bunce(nahodnaBunka, "louka", vybraneBunky):
			pocitadlo += 1

	for i in range(nepruchodne_pocet):
		var nahodnaBunka = nepruchodne_bunky[randi() % celkem_nepruchodne]
		if _spawn_podrost_na_bunce(nahodnaBunka, "nepruchodne", vybraneBunky):
			pocitadlo += 1

	print("Spawnul jsem ", pocitadlo, " podrostů celkem.")

func _spawn_podrost_na_bunce(bunka: Vector2i, biom: String, vybraneBunky: Array) -> bool:

	for y in vybraneBunky:
		if bunka.distance_to(y) < 2:
			return false

	var instancePodrostu = Podrost.instantiate()
	instancePodrostu.position = layer0.map_to_local(bunka)
	instancePodrostu.lokace = biom
	add_child(instancePodrostu)

	vybraneBunky.append(bunka)
	return true

func spawnHubek():
	var bunkySLayer1 = layer1.get_used_cells()
	var vybraneBunky = []
	var pocitadlo = 0

	if bunkySLayer1.is_empty():
		return

	for i in range(100):
		var nahodnaBunka = bunkySLayer1[randi() % bunkySLayer1.size()]
		var tile_data = layer1.get_cell_tile_data(nahodnaBunka)
		if tile_data == null:
			continue


		if tile_data.get_custom_data("lesniHubky"):
			instancujHubku(nahodnaBunka, "lesniHubky", vybraneBunky)
			pocitadlo += 1
		if tile_data.get_custom_data("lucniHubky"):
			instancujHubku(nahodnaBunka, "lucniHubky", vybraneBunky)
			pocitadlo += 1
		if tile_data.get_custom_data("boroveHubky"):
			instancujHubku(nahodnaBunka, "boroveHubky", vybraneBunky)
			pocitadlo += 1
		if tile_data.get_custom_data("brezoveHubky"):
			instancujHubku(nahodnaBunka, "brezoveHubky", vybraneBunky)
			pocitadlo += 1
		if tile_data.get_custom_data("bazineHubky"):
			instancujHubku(nahodnaBunka, "bazineHubky", vybraneBunky)
			pocitadlo += 1

	print("Spawnulo se ", pocitadlo, " hubek")

func instancujHubku(bunka: Vector2i, biom: String, vybraneBunky: Array):
	for y in vybraneBunky:
		if bunka.distance_to(y) < 2:
			return false

	var instanceHubky = Houba.instantiate()
	instanceHubky.position = layer1.map_to_local(bunka)
	instanceHubky.lokace = biom
	add_child(instanceHubky)
	instanceHubky.connect("hrac_vstoupil", Callable($natka, "_on_hrac_vstoupil"))
	instanceHubky.connect("hrac_odesel", Callable($natka, "_on_hrac_odesel"))
	instanceHubky.add_to_group("houby")
	vybraneBunky.append(bunka)
	return true

func _ready():
	$natka.tilemap = $imovables1
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	spawnHubek()
	spawn_stromy_z_tilemapy()
	spawn_podrost()
