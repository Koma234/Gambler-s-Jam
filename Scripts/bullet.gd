
extends Area2D

@export var speed: float = 600.0
@export var damage: int = 2
@export var lifetime: float = 2.0

var direction: Vector2 = Vector2.RIGHT
var timer: float = 0.0


func setup(new_direction: Vector2) -> void:
	direction = new_direction.normalized()
	rotation = direction.angle()


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

	timer += delta

	if timer >= lifetime:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):

		if body.has_method("take_damage"):
			body.take_damage(damage)

		queue_free()
