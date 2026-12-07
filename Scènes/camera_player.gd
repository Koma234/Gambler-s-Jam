extends Camera2D

@onready var camera_limite: CollisionShape2D = $"../../CameraLimite/CollisionShape2D"

func _ready() -> void:
	update_camera_limits()


func update_camera_limits() -> void:
	var shape := camera_limite.shape as RectangleShape2D

	if shape == null:
		push_error("CameraLimite doit utiliser un RectangleShape2D.")
		return

	var center: Vector2 = camera_limite.global_position
	var half_size: Vector2 = shape.size / 2.0

	limit_left = roundi(center.x - half_size.x)
	limit_right = roundi(center.x + half_size.x)
	limit_top = roundi(center.y - half_size.y)
	limit_bottom = roundi(center.y + half_size.y)

	limit_enabled = true
