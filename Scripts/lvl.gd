extends RichTextLabel


func _ready() -> void:
	text = "[rainbow]Level: " + str(XpManager.current_level)

	XpManager.level_up.connect(_on_level_up)


func _on_level_up(new_level: int) -> void:
	text = "[rainbow]Level: " + str(new_level)
