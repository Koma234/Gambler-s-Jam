
extends Node2D

signal aim_direction_changed(direction: Vector2)

@export_category("Gun Stats")
@export var damage: int = 2
@export var fire_rate: float = 0.35
@export var attack_range: float = 300.0

@export_category("Aim")
@export var rotation_speed: float = 15.0

@export_category("Bullet")
@export var bullet_scene: PackedScene

@onready var weapon: Node2D = $Weapon
@onready var muzzle: Marker2D = $Muzzle2

var target: Node2D
var shoot_timer: float = 0.0

var facing_direction: Vector2 = Vector2.RIGHT
var aim_direction: Vector2 = Vector2.RIGHT
var original_weapon_scale: Vector2 = Vector2.ONE


func _ready() -> void:
	original_weapon_scale = weapon.scale


func _physics_process(delta: float) -> void:
	target = find_nearest_enemy()

	if is_instance_valid(target):
		var direction := target.global_position - global_position

		if direction.length_squared() > 0.001:
			aim_direction = direction.normalized()
	else:
		aim_direction = facing_direction

	var target_angle := aim_direction.angle()
	$Sprite2D.flip_v = cos(target_angle) < 0.0

	global_rotation = lerp_angle(
		global_rotation,
		target_angle,
		1.0 - exp(-rotation_speed * delta)
	)

	aim_direction_changed.emit(aim_direction)

	if not is_instance_valid(target):
		return

	shoot_timer -= delta

	if shoot_timer <= 0.0:
		shoot()

		shoot_timer = fire_rate / maxf(
			PlayerStats.fire_rate_multiplier,
			0.01
		)


# =================================
# RECHERCHE DES ENNEMIS
# =================================

func find_nearest_enemy() -> Node2D:
	var nearest_enemy: Node2D = null

	var effective_range := attack_range + PlayerStats.attack_range_bonus
	var nearest_distance := effective_range * effective_range

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue

		if not enemy is Node2D:
			continue

		if enemy.is_queued_for_deletion():
			continue

		if enemy.get("is_dead") == true:
			continue

		var distance := global_position.distance_squared_to(
			enemy.global_position
		)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy

	return nearest_enemy


# =================================
# TIR
# =================================


func shoot() -> void:
	if bullet_scene == null or not is_instance_valid(target):
		return

	var count := maxi(1, PlayerStats.projectile_count)

	var base_direction := (
		target.global_position - muzzle.global_position
	).normalized()

	# Calcul des dégâts avec le multiplicateur
	var final_damage := maxi(
		1,
		roundi(damage * PlayerStats.damage_multiplier)
	)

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
		$Shot.pitch_scale = randf_range(0.9, 1.1)
		$Shot.play()
		bullet.global_position = muzzle.global_position

		bullet.setup(
			direction,
			final_damage,
			PlayerStats.bullet_pierce_count,
			PlayerStats.bullet_ricochet_count,
			PlayerStats.omnivampirism
		)



# =================================
# ORIENTATION DE BASE
# =================================

func set_facing(direction: Vector2) -> void:
	if direction.length_squared() < 0.001:
		return

	facing_direction = direction.normalized()
