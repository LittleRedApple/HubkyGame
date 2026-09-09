extends CanvasLayer

@onready var label = $Label
@onready var label2 = $Label2
@onready var label3 = $Label3
@onready var auto = $Auto
@onready var ovladani = $ovladani
@onready var zakryt = $Zakryt


var full_text1 = "Objevila jsi tajný les o kterém nikdo neví \na mohly by tam růst houby.\nS Fiďubínem jste se tam hned vydali."
var full_text2 = "Blíží se však déšť musíte se vrátit \npřed třetím zahřměním, nebo zmoknete..."
var current_index1 = 0
var current_index2 = 0
var typing_speed = 0.05

func _ready():
	zakryt.modulate.a = 0.0
	auto.modulate.a = 0.0
	ovladani.modulate.a = 0.0
	label3.modulate.a = 0.0
	label.text = ""
	label2.text = ""

	await get_tree().create_timer(1).timeout
	if not $psani.playing:
		$psani.play()
	_type_next_letter()

func _type_next_letter():
	if current_index1 < full_text1.length():
		label.text += full_text1[current_index1]
		current_index1 += 1
		await get_tree().create_timer(typing_speed).timeout
		_type_next_letter()
	if current_index1 >= full_text1.length():
		var tween = create_tween()
		auto.play()
		tween.tween_property(auto, "modulate:a", 1.0, 1.5)
		if current_index2 < full_text2.length() and current_index1 >= full_text1.length():
			label2.text += full_text2[current_index2]
			current_index2 += 1
			await get_tree().create_timer(0.1).timeout
			_type_next_letter()
		if current_index2 >= full_text2.length() and current_index1 >= full_text1.length():
			$psani.stop()
			tween.tween_property(ovladani, "modulate:a", 1.0, 1.5)
			tween.tween_property(label3, "modulate:a", 1.0, 1.5)
func _skip_cinematic():
	$psani.stop()
	var tween = create_tween()
	tween.tween_property(zakryt, "modulate:a", 1.0, 1.5)
	await tween.finished
	if not $prijezdAuta.playing:
		$prijezdAuta.play()
	await get_tree().create_timer(9).timeout
	get_tree().change_scene_to_file("res://sceny/svet.tscn")

func _process(delta):
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_ESCAPE):
		_skip_cinematic()
