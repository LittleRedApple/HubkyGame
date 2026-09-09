extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var typ_stromu: String = ""
@onready var area: Area2D = $Area2D
var cilova_opacity = 1.0

func _ready():

	$Area2D.body_entered.connect(vstup)
	$Area2D.body_exited.connect(vystup)

	match typ_stromu:
		"smrk":
			sprite.animation = pick_random_variant(["smrk1", "smrk2", "smrk3", "smrk4", "smrk5"])
		"briza":
			sprite.animation = pick_random_variant(["briza1", "briza2", "briza3", "briza4", "briza5"])
		"dub":
			sprite.animation = pick_random_variant(["dub1", "dub2", "dub3", "dub4", "dub5"])
		"borovice":
			sprite.animation = pick_random_variant(["boro1", "boro2", "boro3", "boro4", "boro5"])
		"louka":
			sprite.animation = pick_random_variant(["louka1S", "louka2S", "louka3S", "louka4S", "louka5S"])
		_:
			queue_free()

	var animace = $AnimatedSprite2D
	if animace:
		animace.scale = Vector2(0.8 + randf() * 0.4, 0.8 + randf() * 0.4)
		animace.speed_scale = randf_range(0.1, 0.5)

	sprite.play()

func pick_random_variant(varianty: Array) -> String:
	return varianty[randi() % varianty.size()]

func vstup(body):
	if body.is_in_group("player"):
		var tween = create_tween()
		tween.tween_property(self, "modulate:a", 0.3, 0.5)

func vystup(body):
	if body.is_in_group("player"):
		var tween = create_tween()
		tween.tween_property(self, "modulate:a", 1.0, 0.5)
