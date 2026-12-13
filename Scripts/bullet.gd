
extends Area2D

@export_category("Movement")
@export var speed: float = 600.0
@export var lifetime: float = 2.0

@export_category("Ricochet")
@export var ricochet_range: float = 500.0

var direction: Vector2 = Vector2.RIGHT
var damage: int = 2

var pierce_remaining: int = 0
var ricochet_remaining: int = 0
var omnivampirism: float = 0.0

var timer: float = 0.0
var hit_targets: Array[int] = []


func setup(
	new_direction: Vector2,
	new_damage: int = 2,
	new_pierce: int = 0,
	new_ricochet: int = 0,
	new_omnivampirism: float = 0.0
) -> void:
	direction = new_direction.normalized()
	rotation = direction.angle()

	damage = new_damage
	pierce_remaining = maxi(0, new_pierce)
	ricochet_remaining = maxi(0, new_ricochet)
	omnivampirism = new_omnivampirism


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

	timer += delta

	if timer >= lifetime:
		queue_free()


# =================================
# COLLISION AVEC UN ENNEMI
# =================================

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("enemies"):
		return

	if not is_instance_valid(body):
		return

	if body.is_queued_for_deletion():
		return

	if body.get("is_dead") == true:
		return

	var target_id := body.get_instance_id()

	if hit_targets.has(target_id):
		return

	hit_targets.append(target_id)

	# Infliger les dégâts
	if body.has_method("take_damage"):
		body.take_damage(damage)

	# Omnivampirisme
	PlayerStats.apply_omnivampirism(damage)

	# Transpercement
	if pierce_remaining > 0:
		pierce_remaining -= 1
		return

	# Ricochet
	if ricochet_remaining > 0:
		var next_target := find_next_enemy()

		if is_instance_valid(next_target):
			ricochet_remaining -= 1

			direction = global_position.direction_to(
				next_target.global_position
			)

			rotation = direction.angle()
			return

	queue_free()


# =================================
# RECHERCHE POUR LE RICOCHET
# =================================

func find_next_enemy() -> Node2D:
	var nearest_enemy: Node2D = null
	var nearest_distance := ricochet_range * ricochet_range

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue

		if not enemy is Node2D:
			continue

		if enemy.is_queued_for_deletion():
			continue

		if enemy.get("is_dead") == true:
			continue

		if hit_targets.has(enemy.get_instance_id()):
			continue

		var distance := global_position.distance_squared_to(
			enemy.global_position
		)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy

	return nearest_enemy
