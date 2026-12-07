extends Control

@onready var time_label: Label = $"."


func _ready() -> void:
	time_label.text = "00:00"


func _process(_delta: float) -> void:
	if not CrankManager.run_active:
		return

	var total_seconds: int = int(CrankManager.survival_time)

	var minutes: int = floori(float(total_seconds) / 60.0)
	var seconds: int = total_seconds % 60

	time_label.text = "%02d:%02d" % [minutes, seconds]
