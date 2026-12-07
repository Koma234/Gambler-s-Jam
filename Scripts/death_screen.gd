extends CanvasLayer

func _ready() -> void:
	pass

func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Scènes/main_menu.tscn")

func _on_retry_pressed() -> void:
	get_tree().reload_current_scene()
