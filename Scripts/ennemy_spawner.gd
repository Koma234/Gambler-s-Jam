
extends Node2D

signal hit_p

@export_category("Spawner")
@export var mushroom_scene: PackedScene
@export var spawn_timer: Timer

@export_category("Apparition")
@export var spawn_margin: float = 100.0
@export var minimum_player_distance: float = 450.0
@export var maximum_spawn_attempts: int = 20

@export_category("Difficulté")
@export var base_max_enemies: int = 8
@export var base_spawn_interval: float = 2.5

var player: Node2D


func _ready() -> void:
	randomize()

	player = get_tree().get_first_node_in_group("player") as Node2D

	if not player:
		push_warning("Aucun joueur trouvé dans le groupe player !")

	if not mushroom_scene:
		push_warning("Aucune scène ennemi assignée !")

	if not spawn_timer:
		push_warning("Aucun Timer assigné !")
	else:
		spawn_timer.wait_time = base_spawn_interval

	if not CrankManager.run_active:
		CrankManager.reset_run()


func _on_timer_timeout() -> void:
	if not is_instance_valid(player):
		return

	if not mushroom_scene or not spawn_timer:
		return

	var enemies: Array[Node] = get_tree().get_nodes_in_group("enemies")

	var maximum: int = maxi(
		base_max_enemies,
		CrankManager.get_max_enemies()
	)

	spawn_timer.wait_time = CrankManager.get_spawn_interval(
		base_spawn_interval
	)

	if enemies.size() >= maximum:
		return

	var spawn_position := get_spawn_position()

	if spawn_position == Vector2.INF:
		return

	var mushroom := mushroom_scene.instantiate() as CharacterBody2D

	if mushroom == null:
		return

	get_tree().current_scene.add_child(mushroom)
	mushroom.global_position = spawn_position

	mushroom.apply_crank_difficulty(
		CrankManager.get_enemy_health_multiplier(),
		CrankManager.get_enemy_speed_multiplier()
	)

	mushroom.hit_player.connect(hit)


func get_spawn_position() -> Vector2:
	var viewport_size := get_viewport().get_visible_rect().size
	var camera := get_viewport().get_camera_2d()

	var screen_center: Vector2

	if camera:
		screen_center = camera.get_screen_center_position()
	else:
		screen_center = player.global_position

	for attempt in range(maximum_spawn_attempts):
		var side := randi_range(0, 3)
		var position_on_screen: Vector2

		match side:
			0: # Haut
				position_on_screen = Vector2(
					randf_range(0.0, viewport_size.x),
					-spawn_margin
				)

			1: # Bas
				position_on_screen = Vector2(
					randf_range(0.0, viewport_size.x),
					viewport_size.y + spawn_margin
				)

			2: # Gauche
				position_on_screen = Vector2(
					-spawn_margin,
					randf_range(0.0, viewport_size.y)
				)

			3: # Droite
				position_on_screen = Vector2(
					viewport_size.x + spawn_margin,
					randf_range(0.0, viewport_size.y)
				)

		var world_position := screen_center + (
			position_on_screen - viewport_size * 0.5
		)

		if world_position.distance_to(player.global_position) >= minimum_player_distance:
			return world_position

	return Vector2.INF


func hit() -> void:
	hit_p.emit()
