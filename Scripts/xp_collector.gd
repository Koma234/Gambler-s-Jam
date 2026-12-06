extends Area2D

@onready var collision: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	if collision.shape:
		collision.shape = collision.shape.duplicate()

	update_pickup_range()

	if not PlayerStats.stats_changed.is_connected(update_pickup_range):
		PlayerStats.stats_changed.connect(update_pickup_range)

func update_pickup_range() -> void:
	if collision.shape is CircleShape2D:
		collision.shape.radius = PlayerStats.get_xp_pickup_radius()


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("xp_orbs"):
		if area.has_method("collect"):
			area.collect()
