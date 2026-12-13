
extends Node2D

signal hit_p

@export_category("Spawner")
@export var mushroom_scene: PackedScene
@export var rat_scene: PackedScene
@export var rat_spawn_chance: float = 0.25
@export var spawn_timer: Timer

@export_category("Apparition")
@export var spawn_margin: float = 100.0
@export var minimum_player_distance: float = 450.0
@export var maximum_spawn_attempts: int = 20

@export_category("Groupes")
@export_range(1, 15, 1) var min_group_size: int = 2
@export_range(1, 15, 1) var max_group_size: int = 5
@export var group_radius: float = 100.0
@export var crank_group_bonus: int = 5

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

	# Bonus de taille des groupes selon le CRANK
	var difficulty_bonus: int = mini(
		int(CrankManager.get_difficulty() / 5.0),
		crank_group_bonus
	)

	var current_max_group: int = max_group_size + difficulty_bonus

	# Taille aléatoire du groupe
	var group_size: int = randi_range(
		min_group_size,
		current_max_group
	)

	# Ne pas dépasser le nombre maximal d'ennemis
	var available_slots: int = maximum - enemies.size()
	group_size = mini(group_size, available_slots)

	if group_size <= 0:
		return

	# Position centrale du groupe
	var group_center: Vector2 = get_spawn_position()

	if group_center == Vector2.INF:
		return

	# Faire apparaître les ennemis autour du centre
	for i in range(group_size):
		var angle: float = randf_range(0.0, TAU)
		var distance: float = sqrt(randf()) * group_radius

		var offset: Vector2 = Vector2.from_angle(angle) * distance
		var spawn_position: Vector2 = group_center + offset

		spawn_enemy(spawn_position)


func spawn_enemy(spawn_position: Vector2) -> void:
	var enemy_scene: PackedScene

	# Choix aléatoire du monstre
	if rat_scene and randf() < rat_spawn_chance:
		enemy_scene = rat_scene
	else:
		enemy_scene = mushroom_scene

	if not enemy_scene:
		return

	var enemy: CharacterBody2D = enemy_scene.instantiate() as CharacterBody2D

	if enemy == null:
		return

	get_tree().current_scene.add_child(enemy)

	enemy.global_position = spawn_position

	enemy.apply_crank_difficulty(
		CrankManager.get_enemy_health_multiplier(),
		CrankManager.get_enemy_speed_multiplier()
	)

	enemy.hit_player.connect(hit)


func get_spawn_position() -> Vector2:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var camera: Camera2D = get_viewport().get_camera_2d()

	var screen_center: Vector2

	if camera:
		screen_center = camera.get_screen_center_position()
	else:
		screen_center = player.global_position

	for attempt in range(maximum_spawn_attempts):
		var side: int = randi_range(0, 3)
		var position_on_screen: Vector2

		match side:
			0:
				position_on_screen = Vector2(
					randf_range(0.0, viewport_size.x),
					-spawn_margin
				)
			1:
				position_on_screen = Vector2(
					randf_range(0.0, viewport_size.x),
					viewport_size.y + spawn_margin
				)
			2:
				position_on_screen = Vector2(
					-spawn_margin,
					randf_range(0.0, viewport_size.y)
				)
			3:
				position_on_screen = Vector2(
					viewport_size.x + spawn_margin,
					randf_range(0.0, viewport_size.y)
				)

		var world_position: Vector2 = screen_center + (
			position_on_screen - viewport_size * 0.5
		)

		if world_position.distance_to(player.global_position) >= minimum_player_distance:
			return world_position

	return Vector2.INF


func hit() -> void:
	hit_p.emit()
