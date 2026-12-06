
extends Node2D

@export_category("Gun Stats")
@export var damage: int = 2
@export var fire_rate: float = 0.35
@export var attack_range: float = 300.0

@export_category("Bullet")
@export var bullet_scene: PackedScene

@onready var muzzle: Marker2D = $Muzzle

var target: Node2D
var shoot_timer: float = 0.0


func _physics_process(delta: float) -> void:
	target = find_nearest_enemy()

	if not is_instance_valid(target):
		return

	# Rotation vers l'ennemi
	var direction = target.global_position - global_position
	global_rotation = direction.angle()

	# Tir automatique
	shoot_timer -= delta

	if shoot_timer <= 0.0:
		shoot()
		shoot_timer = fire_rate


func find_nearest_enemy() -> Node2D:
	var nearest_enemy: Node2D = null
	var nearest_distance: float = attack_range * attack_range

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue

		if not enemy is Node2D:
			continue

		if enemy.is_queued_for_deletion():
			pass

		var distance = global_position.distance_squared_to(
			enemy.global_position
		)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy

	return nearest_enemy


func shoot() -> void:
	if bullet_scene == null:
		return

	if not is_instance_valid(target):
		return

	var player = get_tree().get_first_node_in_group("player")

	if player == null:
		return

	var bullet = bullet_scene.instantiate()

	var direction = (
		target.global_position - muzzle.global_position
	).normalized()

	get_tree().current_scene.add_child(bullet)

	bullet.global_position = muzzle.global_position
	bullet.setup(direction)

	# Calcul des dégâts avec les améliorations
	var final_damage: int = roundi(
		damage * player.damage_multiplier
	)

	bullet.damage = final_damage
