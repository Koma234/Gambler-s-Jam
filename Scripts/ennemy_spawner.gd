extends Node2D

@onready var main: Node = get_node("/root/Game")

signal hit_p

var mushroom_scene: PackedScene = preload("res://Scènes/mushrooms.tscn")
var spawn_points: Array[Marker2D] = []

func _ready() -> void:
	randomize()

	for child in get_children():
		if child is Marker2D:
			spawn_points.append(child)


func _on_timer_timeout() -> void:
	if spawn_points.is_empty():
		return
	
	var enemies = get_tree().get_nodes_in_group("enemies")
	if enemies.size() < get_parent().max_enemies:
		var spawn = spawn_points[randi() % spawn_points.size()]

		var mushroom = mushroom_scene.instantiate()

		main.add_child(mushroom)
		mushroom.global_position = spawn.global_position
		mushroom.hit_player.connect(hit)
		mushroom.add_to_group("enemies")

func hit():
	hit_p.emit()
