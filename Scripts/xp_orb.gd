extends Area2D

@export_category("XP")
@export var xp_amount: int = 5

@export_category("Aimantation")
@export var magnet_range: float = 80.0
@export var recoil_distance: float = 28.0
@export var recoil_speed: float = 180.0
@export var initial_speed: float = 250.0
@export var max_speed: float = 1100.0
@export var acceleration: float = 1800.0

var player: Node2D
var xp_bar: Control

var collected: bool = false
var mode: String = "idle"

var recoil_target: Vector2
var current_speed: float = 0.0


func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node2D
	xp_bar = get_tree().get_first_node_in_group("xp_bar") as Control


func _process(delta: float) -> void:
	if collected or not is_instance_valid(player):
		return

	match mode:
		"idle":
			_check_magnet()

		"recoil":
			_play_recoil(delta)

		"attracted":
			_move_to_xp_bar(delta)


func _check_magnet() -> void:
	var distance := global_position.distance_to(player.global_position)

	if distance <= magnet_range:
		var direction := global_position - player.global_position

		if direction.length_squared() < 0.001:
			direction = Vector2.RIGHT

		recoil_target = global_position + direction.normalized() * recoil_distance
		mode = "recoil"


func _play_recoil(delta: float) -> void:
	global_position = global_position.move_toward(
		recoil_target,
		recoil_speed * delta
	)

	if global_position.distance_to(recoil_target) < 3.0:
		mode = "attracted"
		current_speed = initial_speed


func _move_to_xp_bar(delta: float) -> void:
	var target_position: Vector2

	# Position de la barre d'XP convertie en coordonnées du monde
	if is_instance_valid(xp_bar):
		var target_screen := xp_bar.get_global_transform_with_canvas() * (xp_bar.size * 0.5)
		target_position = get_viewport().get_canvas_transform().affine_inverse() * target_screen
	else:
		# Si la barre n'est pas trouvée, l'orbe rejoint le joueur
		target_position = player.global_position

	current_speed = move_toward(
		current_speed,
		max_speed,
		acceleration * delta
	)

	global_position = global_position.move_toward(
		target_position,
		current_speed * delta
	)

	if global_position.distance_to(target_position) < 18.0:
		_collect()


func _collect() -> void:
	if collected:
		return

	collected = true

	XpManager.add_xp(xp_amount)

	queue_free()
