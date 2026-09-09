extends Control

@onready var vbox = $Panel / VBoxContainer

func _ready():
	$amb.play()
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(600, 800))

	$tlacitka / hrat.pressed.connect(_on_hrat_pressed)
	$tlacitka / ukoncit.pressed.connect(_on_ukoncit_pressed)

	$Panel.visible = false


func _on_hrat_pressed():
	prehratKlik()
	await get_tree().create_timer(1).timeout

	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	get_tree().change_scene_to_file("res://cinematic.tscn")

func _on_ukoncit_pressed():
	prehratKlik()
	get_tree().quit()

func prehratKlik():
	if not $klik.playing:
		$klik.play()

func zobrazTop3JSON():

	for child in vbox.get_children():
		child.queue_free()

	var file_path = "user://skore.json"
	if not FileAccess.file_exists(file_path):
		var label = Label.new()
		label.text = "Žádná skóre k dispozici."
		vbox.add_child(label)
		return

	var content = FileAccess.get_file_as_string(file_path)

	var zaznamy: Array = []
	var ok = true
	var result = []
	result = JSON.parse_string(content)
	if typeof(result) != TYPE_ARRAY:
		ok = false

	if not ok:
		var label = Label.new()
		label.text = "Chybná data."
		vbox.add_child(label)
		return
	else:
		zaznamy = result


	zaznamy.sort_custom( func(a, b):
		return int(b["celkove_skore"]) - int(a["celkove_skore"])
	)


	var top3 = zaznamy.slice(0, min(3, zaznamy.size()))


	for z in top3:
		var label = Label.new()
		label.text = "%s | CelkoveSkore: %d | NejlepsiHubka: %d" % [z["datum"], z["celkove_skore"], z["nejlepsi_hubka"]]
		vbox.add_child(label)
