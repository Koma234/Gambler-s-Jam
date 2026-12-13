extends CanvasLayer

func _ready() -> void:
	add_to_group("show_fps")
	visible = SettingsManager.show_fps

func _process(_delta: float) -> void:
	$Label.text = "FPS: %d" % Engine.get_frames_per_second()
