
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

	var direction := target.global_position - global_position
	global_rotation = direction.angle()

	shoot_timer -= delta

	if shoot_timer <= 0.0:
		shoot()
		shoot_timer = fire_rate / maxf(
			PlayerStats.fire_rate_multiplier,
			0.01
		)


func find_nearest_enemy() -> Node2D:
	var nearest_enemy: Node2D = null

	var effective_range := (
		attack_range + PlayerStats.attack_range_bonus
	)

	var nearest_distance := effective_range * effective_range

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue

		if not enemy is Node2D:
			continue

		if enemy.is_queued_for_deletion():
			continue

		var distance := global_position.distance_squared_to(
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

	var count := maxi(1, PlayerStats.projectile_count)

	var base_direction := (
		target.global_position - muzzle.global_position
	).normalized()

	for i in range(count):
		var bullet = bullet_scene.instantiate()

		var angle := 0.0

		if count > 1:
			var t := float(i) / float(count - 1)

			angle = deg_to_rad(
				lerpf(
					-PlayerStats.projectile_spread_degrees / 2.0,
					PlayerStats.projectile_spread_degrees / 2.0,
					t
				)
			)

		var direction := base_direction.rotated(angle)

		get_tree().current_scene.add_child(bullet)

		bullet.global_position = muzzle.global_position
		bullet.setup(direction)

		bullet.damage = roundi(
			damage * PlayerStats.damage_multiplier
		)
