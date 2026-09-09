extends CharacterBody2D

@onready var natkaAnim = $AnimatedSprite2D

@onready var casovac: Timer = $Casovac
@onready var KonecHry = $Konec
@onready var sbirani = $rectangel
@onready var sberobrazek = $rectangel / sber
@onready var kosik = $Kosik
@onready var labelKosikBody = $Kosik / Sprite2D / tabulkaKosik / skore
@onready var labelKosikPocetHub = $Kosik / Sprite2D / tabulkaKosik / pocet
@onready var labelKosikNejlepsiHouba = $Kosik / Sprite2D / tabulkaKosik / nejHubka
@onready var labelJmenoNejHubky = $Kosik / Sprite2D / tabulkaKosik / nejHubkaNazev

@onready var nazev_label = $rectangel / sber / tabulka / nazevHubky
@onready var jed_label = $rectangel / sber / tabulka / jedovata
@onready var velikost_label = $rectangel / sber / tabulka / velikost
@onready var cerv_label = $rectangel / sber / tabulka / cerv
@onready var slim_label = $rectangel / sber / tabulka / slim
@onready var plisen_label = $rectangel / sber / tabulka / plisen
@onready var celkem_label = $rectangel / sber / tabulka / celkem
@onready var domuMenu = $jedemDom
@onready var pusinka = $pusinka

var fidubin: Node = null

var tilemap: TileMap
var player_pos = global_position

var CasVyprsel = false

var CelkoveSKORE: int = 0
var AktualniSmer = "none"
var posledniVektor = Vector2.ZERO
var casDrzeni = 0.0
var zpozdeni = 0.05
var casovacSberu = 2
var aktualni_houba: Node = null
var pocet_hub: int = 0
var kosikOtevren = false
var jmenoHubky
var nejlepsiHubkaBody: int = 0
var nejlepsiHubkaJmeno = "Zatím nic"
var delka_casovace: = 600
var hrom_count = 0

var vratitSeOtevreno = false
var faktSeVratit = false

var stav = "idle"
var nesbira = true

var atributy = {
	"velikost": 0, 
	"cerv": 0, 
	"slim": 0, 
	"plisen": 0
}

var jedovatost_hub = {

	"Muchomůrka zelená": "Smrtelná", 
	"Vláknice začervenalá": "Smrtelná", 


	"Muchomůrka červená": "Jedovatá", 
	"Muchomůrka tygrovaná": "Jedovatá", 
	"Můchomůrka jízlivá": "Jedovatá", 
	"Krásnorůžek lepkavý": "Jedovatá", 
	"Ucháč obecný": "Jedovatá", 
	"Muchomůrka šedivka": "Jedovatá", 


	"Hřib kříšť": "Nejedlá", 
	"Hřib žluč": "Nejedlá", 
	"Čechratice černohuňatá": "Nejedlá", 


	"Hřib borový": "Jedlá", 
	"Hřib královský": "Jedlá", 
	"Hřib hnědý": "Jedlá", 
	"Hřib smrkový": "Jedlá", 
	"Hřib žlutomasý": "Jedlá", 
	"Hřib kovář": "Jedlá", 
	"Křemenáč březový": "Jedlá", 
	"Kozák březový": "Jedlá", 
	"Klouzek sličný": "Jedlá", 
	"Holubinka mandlová": "Jedlá", 
	"Pýchavka obrovská": "Jedlá", 
	"Bedla vysoká": "Jedlá", 
	"Smrž obecný": "Jedlá", 
	"Lakovka ametystová": "Jedlá", 
	"Stroček trubkovitý": "Jedlá", 
	"Liška obecná": "Jedlá", 
	"Kotrč kadeřavý": "Jedlá", 


	"Fiďova ztracená rybička": "Nejedlá", 
	"Obal od sušenky": "Nejedlá"
}


func _ready():
	fidubin = get_tree().get_root().get_node("svet/fidubin")

	if fidubin == null:
		push_warning("❌ Fidubin nebyl nalezen ve stromu!")
	else:
		$Casovac.timeout.connect( func():
			fidubin.zacni_jit_k_hracce()
)
	casovac.wait_time = delka_casovace
	casovac.one_shot = true
	pusinka.visible = false
	casovac.start()
	casovac.timeout.connect(_on_casovac_timeout)
	domuMenu.visible = false
	kosik.modulate.a = 0.0
	sberobrazek.modulate.a = 0.0
	sbirani.modulate.a = 0.0
	KonecHry.modulate.a = 0.0
	$AnimatedSprite2D.play("stoji_dolu")
	for houba in get_tree().get_nodes_in_group("houby"):
		pripoj_signaly_k_hoube(houba)

func stojimNaAute() -> bool:

	var cell = tilemap.local_to_map(global_position)
	var tile_data = tilemap.get_cell_tile_data(0, cell)
	if tile_data != null:
		var custom_data = tile_data.get_custom_data("jedemDom")
		if custom_data:
			return true
			print("Stojíš na správném tile s 'jedemDom'!")
		else:
			print("Tento tile není správný.")
			return false
	return false

func _physics_process(delta):
	if not $ambient.playing:
		$ambient.play()
	pocitaniHromu()
	var rychlost: float = 30
	natkaAnim.speed_scale = 1
	natkaAnim.skew = 0
	$chuze.pitch_scale = 1
	var vektor: = Vector2.ZERO
	if nesbira and kosikOtevren == false and CasVyprsel == false and vratitSeOtevreno == false:
		if Input.is_action_pressed("ui_right"):
			vektor.x += 1
		if Input.is_action_pressed("ui_left"):
			vektor.x -= 1
		if Input.is_action_pressed("ui_down"):
			vektor.y += 1
		if Input.is_action_pressed("ui_up"):
			vektor.y -= 1
		if Input.is_key_pressed(KEY_SHIFT) and vektor != Vector2.ZERO:
			rychlost = 50
			natkaAnim.speed_scale = 1.5
			$chuze.pitch_scale = 1.5
			position.y += sin(Time.get_ticks_msec() / 50.0) * 0.2
			if urceni_smeru(vektor) == "vlevo" or urceni_smeru(vektor) == "dolu_vlevo" or urceni_smeru(vektor) == "nahoru_vlevo":
				natkaAnim.skew = -0.1
			elif urceni_smeru(vektor) == "vpravo" or urceni_smeru(vektor) == "dolu_vpravo" or urceni_smeru(vektor) == "nahoru_vpravo":
				natkaAnim.skew = 0.1


	if Input.is_action_just_pressed("ui_accept") and vektor == Vector2.ZERO and stav != "sber":
		if aktualni_houba:
			stav = "sber"
			nesbira = false
			if not $sbiraniZvuk.playing:
				$sbiraniZvuk.play()
			await get_tree().create_timer(2.0).timeout
			seber_houbu(aktualni_houba)
		else:
			print("Žádná houba poblíž!")
	else:
		if vektor != Vector2.ZERO:
			stav = "move"
		elif nesbira:
			stav = "idle"

	if Input.is_action_just_pressed("ui_cancel"):
		if vratitSeOtevreno:
			doHry()
		elif stojimNaAute():
			doMenu()
	if Input.is_key_pressed(KEY_D) and faktSeVratit:
		get_tree().change_scene_to_file("res://main_menu.tscn")

	if Input.is_action_just_pressed("KosikInput") and stav != "sber":
		if not $sbiraniZvuk.playing:
			$sbiraniZvuk.play()
		if kosikOtevren:
			zavriKosik()
		else:
			otevriKosik()

	if Input.is_key_pressed(KEY_D) and nesbira == false:
		sbirani.modulate.a = 0.0
		sberobrazek.modulate.a = 0.0
		nesbira = true
		stav = "idle"


	if vektor != posledniVektor:
		posledniVektor = vektor
		casDrzeni = 0.0
	else:
		casDrzeni += delta

	if casDrzeni >= zpozdeni and vektor != Vector2.ZERO:
		AktualniSmer = urceni_smeru(vektor)


	if stav == "move":
		velocity = vektor.normalized() * rychlost
		if not $chuze.playing:
			$chuze.play()
	else:
		velocity = Vector2.ZERO
		$chuze.stop()


	move_and_slide()
	animace()

func doMenu():
	vratitSeOtevreno = true
	domuMenu.visible = true
	faktSeVratit = true

func doHry():
	vratitSeOtevreno = false
	domuMenu.visible = false
	faktSeVratit = false

func seber_houbu(houba):
	sbirani.modulate.a = 1.0
	sberobrazek.modulate.a = 1.0
	houba.queue_free()
	aktualni_houba = null



	var celkem = randi_range(0, 100)


	var a = randf()
	var b = randf()
	var c = randf()
	var total = a + b + c

	atributy["cerv"] = int((a / total) * celkem)
	atributy["slim"] = int((b / total) * celkem)
	atributy["plisen"] = celkem - atributy["cerv"] - atributy["slim"]


	atributy["velikost"] = randi_range(1, 100)


	nazev_label.text = jmenoHubky
	var jedovatost = prirazeniJedovatosti(jmenoHubky)
	jed_label.text = jedovatost
	if jedovatost == "Jedlá":
		jed_label.modulate = Color(0, 1, 0, 1)
	elif jedovatost == "Nejedlá":
		jed_label.modulate = Color(1, 1, 0, 1)
	elif jedovatost == "Jedovatá":
		jed_label.modulate = Color(1, 0, 0, 1)
	elif jedovatost == "Smrtelná":
		jed_label.modulate = Color(1, 0, 0, 1)

	pripisovaniLabelu(velikost_label, atributy["velikost"])
	pripisovaniLabelu(cerv_label, atributy["cerv"])
	pripisovaniLabelu(slim_label, atributy["slim"])
	pripisovaniLabelu(plisen_label, atributy["plisen"])

	spocitej_body(jmenoHubky, atributy["velikost"], atributy["cerv"], atributy["slim"], atributy["plisen"], jedovatost)

	pocet_hub += 1

func otevriKosik():
	kosik.modulate.a = 1.0
	labelKosikBody.text = str(int(CelkoveSKORE))
	labelKosikPocetHub.text = str(int(pocet_hub))
	labelKosikNejlepsiHouba.text = str(int(nejlepsiHubkaBody))
	labelJmenoNejHubky.text = "(" + nejlepsiHubkaJmeno + ")"
	kosikOtevren = true

func zavriKosik():
	kosik.modulate.a = 0.0
	kosikOtevren = false

func prirazeniJedovatosti(jmeno) -> String:
	if jmeno in jedovatost_hub:
		return jedovatost_hub[jmeno]
	else:
		return "Neznámá"

func pripisovaniLabelu(label: Label, target_value: int):

	if target_value >= 66:
		if label == velikost_label:
			label.modulate = Color(0, 1, 0, 1)
		else:
			label.modulate = Color(1, 0, 0, 1)
	elif target_value >= 33:
		label.modulate = Color(1, 1, 0, 1)
	elif target_value >= 0:
		if label == velikost_label:
			label.modulate = Color(1, 0, 0, 1)
		else:
			label.modulate = Color(0, 1, 0, 1)

	var tween = create_tween()
	tween.tween_method(
		func(value):
		label.text = str(int(value)) + "%"
		, 
		0.0, 
		target_value, 
		1.5
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func spocitej_body(nazev, velikost: int, cerv: int, slim: int, plisen: int, jed):

	var body = velikost + (100 - slim) + (100 - plisen) - cerv

	if jed == "Nejedlá":
		body = body / 3
	elif jed == "Jedovatá":
		body = body - 300
		if not $jedo.playing:
			$jedo.play()
	elif jed == "Smrtelná":
		body = body - 500
	elif jed == "Jedlá":
		if not $jedla.playing:
			$jedla.play()

	var tween = create_tween()
	tween.tween_method(
		func(value):
		celkem_label.text = str(int(value))
		, 
		0.0, 
		body, 
		1.5
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	if body > nejlepsiHubkaBody:
		nejlepsiHubkaBody = body
		nejlepsiHubkaJmeno = nazev

	CelkoveSKORE += body

func pripoj_signaly_k_hoube(houba):
	if not houba.is_connected("hrac_vstoupil", Callable(self, "_on_hrac_vstoupil")):
		houba.connect("hrac_vstoupil", Callable(self, "_on_hrac_vstoupil"))
	if not houba.is_connected("hrac_odesel", Callable(self, "_on_hrac_odesel")):
		houba.connect("hrac_odesel", Callable(self, "_on_hrac_odesel"))

func _on_hrac_vstoupil(houba):
	aktualni_houba = houba
	print("Vstoupil do houby:", houba.JmenoHouby)
	jmenoHubky = houba.JmenoHouby

func _on_hrac_odesel(houba):
	if aktualni_houba == houba:
		aktualni_houba = null

func urceni_smeru(v: Vector2) -> String:
	if v == Vector2(1, -1):
		return "nahoru_vpravo"
	elif v == Vector2(-1, -1):
		return "nahoru_vlevo"
	elif v == Vector2(1, 1):
		return "dolu_vpravo"
	elif v == Vector2(-1, 1):
		return "dolu_vlevo"
	elif v.x > 0:
		return "vpravo"
	elif v.x < 0:
		return "vlevo"
	elif v.y > 0:
		return "dolu"
	elif v.y < 0:
		return "nahoru"
	return AktualniSmer
func animace():
	var smer = AktualniSmer

	match stav:
		"move":
			_play_anim(smer, "chodi")
		"idle":
			_play_anim(smer, "stoji")
		"sber":
			_play_anim(smer, "sbira")
func _play_anim(smer: String, prefix: String):
	var anim = $AnimatedSprite2D
	anim.flip_h = false
	if CasVyprsel == false:
		match smer:
			"vpravo":
				anim.flip_h = false
				anim.play("%s_bok" % prefix)
			"vlevo":
				anim.flip_h = true
				anim.play("%s_bok" % prefix)
			"nahoru":
				anim.play("%s_nahoru" % prefix)
			"dolu":
				anim.play("%s_dolu" % prefix)
			"nahoru_vpravo":
				anim.flip_h = false
				anim.play("%s_bok_nahoru" % prefix)
			"nahoru_vlevo":
				anim.flip_h = true
				anim.play("%s_bok_nahoru" % prefix)
			"dolu_vpravo":
				anim.flip_h = false
				anim.play("%s_bok_dolu" % prefix)
			"dolu_vlevo":
				anim.flip_h = true
				anim.play("%s_bok_dolu" % prefix)

func _on_casovac_timeout():
	print("💧 Čas vypršel – spouštím déšť!")
	spust_dest()
	ulozSkore()
	CasVyprsel = true
	$AnimatedSprite2D.play("volani")
	await get_tree().create_timer(2.0).timeout
	if true:
		if not $volani.playing:
			$volani.play()

func spust_posledni_animaci():
	pusinka.visible = true
	pusinka.play()
	if not $kiss.playing:
		$kiss.play()
	await get_tree().create_timer(2).timeout
	get_tree().change_scene_to_file("res://main_menu.tscn")



func pocitaniHromu():
	var zbyva_casu = $Casovac.time_left

	if hrom_count == 0 and zbyva_casu < (delka_casovace * 2 / 3):
		if not $hrom.playing:
			$hrom.play()
		hrom_count += 1


	elif hrom_count == 1 and zbyva_casu < (delka_casovace / 2):
		if not $hrom.playing:
			$hrom.play()
		hrom_count += 1


	elif hrom_count == 2 and zbyva_casu < 15:
		if not $hrom.playing:
			$hrom.play()
		hrom_count += 1


func spust_dest():
	var tween = get_tree().create_tween()
	tween.tween_property(KonecHry, "modulate:a", 1.0, 2.0)
	if not $dest.playing:
		$dest.play()

func ulozSkore():
	var file_path = "user://skore.json"

	var novy_zaznam = {
		"datum": Time.get_datetime_string_from_system(), 
		"celkove_skore": CelkoveSKORE, 
		"nejlepsi_hubka": nejlepsiHubkaBody
	}

	var zaznamy = []


	if FileAccess.file_exists(file_path):
		var content = FileAccess.get_file_as_string(file_path)
		var result = JSON.parse_string(content)


		if result != null and typeof(result) == TYPE_ARRAY:
			zaznamy = result


	zaznamy.append(novy_zaznam)


	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(zaznamy, "\t"))
		file.close()
		print("Skóre uloženo do JSON")
	else:
		print("Chyba při zapisování JSON skóre")
