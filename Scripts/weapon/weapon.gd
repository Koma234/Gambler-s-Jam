
class_name Weapon
extends Node2D

@export_category("Weapon Stats")
@export var damage: int = 1
@export var attack_interval: float = 0.5
@export var attack_range: float = 300.0

@export_category("Visuals")
@export var rotation_offset: float = 0.0

var target: Node2D
var attack_timer: float = 0.0


func _physics_process(delta: float) -> void:
	attack_timer -= delta

	target = find_nearest_enemy()

	if not is_instance_valid(target):
		return

	# Orienter l'arme vers la cible
	var direction = target.global_position - global_position
	global_rotation = direction.angle() + rotation_offset

	# Attaque automatique
	if attack_timer <= 0.0:
		attack(target)
		attack_timer = attack_interval


func find_nearest_enemy() -> Node2D:
	var nearest_enemy: Node2D = null
	var nearest_distance: float = attack_range * attack_range

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue

		if not enemy is Node2D:
			continue

		var distance = global_position.distance_squared_to(
			enemy.global_position
		)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy

	return nearest_enemy


# Chaque arme possède sa propre attaque.
func attack(_target: Node2D) -> void:
	pass
