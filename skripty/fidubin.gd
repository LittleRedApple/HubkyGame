extends Node2D

@export var move_radius: float = 200.0
@export var speed: float = 25.0
@export var idle_time: float = 2.0
@export var tilemap_path: NodePath = "../TileMap/Layer1"

var tilemap: TileMapLayer
var used_cells: Array
var target_position: Vector2
var state: String = "idle"
var idle_timer: float = 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@onready var area = $Area2D
@onready var zvuk = $chuze
@onready var hrac = get_tree().get_root().get_node("svet/natka")


var aktivni_pohyb = false

var zpravy = [
	"Ne, neumím chodit diagonálně!", 
	"Miluju tě", 
	"Už zahřmělo?", 
	"Jdu hledat, mistře", 
	"Nou, neponesu košík"
]

func _ready():
	$Label.visible = false
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	tilemap = get_node(tilemap_path)
	randomize()
	sprite.play("idle_dolu")

	used_cells = tilemap.get_used_cells()
	pick_new_target()

func _process(delta):
	if aktivni_pohyb:

		var smer = (hrac.global_position - global_position).normalized()
		global_position += smer * speed * 1.5 * delta
		update_animation(smer)


		if global_position.distance_to(hrac.global_position) < 10:
			if hrac.is_in_group("player"):
				hrac.spust_posledni_animaci()
			queue_free()
		return


	match state:
		"idle":
			zvuk.stop()
			idle_timer -= delta
			if idle_timer <= 0.0:
				pick_new_target()
				state = "walk"
				update_animation(Vector2.ZERO)

		"walk":
			if not zvuk.playing:
				zvuk.play()
			var direction = (target_position - global_position)
			if direction.length() > 0:
				direction = direction.normalized()
				global_position += direction * speed * delta
				update_animation(direction)

			if global_position.distance_to(target_position) < 5.0:
				state = "idle"
				idle_timer = idle_time
				update_animation(Vector2.ZERO)




func pick_new_target():
	if used_cells.is_empty():
		push_warning("TileMapLayer nemá žádné buňky.")
		return

	var nearby: Array = []
	for cell in used_cells:
		var world_pos = tilemap.to_global(tilemap.map_to_local(cell))
		if global_position.distance_to(world_pos) <= move_radius:
			nearby.append(world_pos)

	if nearby.is_empty():
		var random_cell = used_cells[randi() % used_cells.size()]
		target_position = tilemap.to_global(tilemap.map_to_local(random_cell))
	else:
		target_position = nearby[randi() % nearby.size()]




func update_animation(direction: Vector2):
	if direction == Vector2.ZERO:
		sprite.play(get_idle_anim())
		return

	if abs(direction.x) > abs(direction.y):
		sprite.flip_h = direction.x < 0
		sprite.play("chodi_bok")
		last_dir = "side"
	elif direction.y < 0:
		sprite.play("chodi_nahoru")
		last_dir = "up"
	else:
		sprite.play("chodi_dolu")
		last_dir = "down"




var last_dir: String = "down"

func get_idle_anim() -> String:
	match last_dir:
		"up": return "idle_nahoru"
		"down": return "idle_dolu"
		"side": return "idle_bok"
		_: return "idle"

func _on_body_entered(body):
	if body.name == "natka":
		$Label.visible = true
		var nahodna_zprava = zpravy[randi() % zpravy.size()]
		$Label.text = nahodna_zprava

func _on_body_exited(body):
	if body.name == "natka":
		$Label.visible = false




func zacni_jit_k_hracce():
	aktivni_pohyb = true
