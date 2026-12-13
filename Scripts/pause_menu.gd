
extends Control

@onready var settings_menu = $TextureRect/SettingsMenu

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	settings_menu.visible = false


# =====================================
# PAUSE / REPRISE
# =====================================

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause") or event.is_echo():
		return

	if PlayerStats.dead:
		return

	if settings_menu.visible:
		return

	if visible:
		resume_game()
	else:
		pause_game()

	get_viewport().set_input_as_handled()


func pause_game() -> void:
	visible = true
	get_tree().paused = true


func resume_game() -> void:
	settings_menu.visible = false
	visible = false
	get_tree().paused = false


# =====================================
# BOUTONS
# =====================================

func _on_resume_pressed() -> void:
	$Click.pitch_scale = randf_range(0.9, 1.1)
	$Click.play()
	resume_game()

func _on_settings_pressed() -> void:
	$Click.pitch_scale = randf_range(0.9, 1.1)
	$Click.play()
	settings_menu.open_menu()

func _on_main_menu_pressed() -> void:
	$Click.pitch_scale = randf_range(0.9, 1.1)
	$Click.play()
	get_tree().paused = false
	Engine.time_scale = 1.0

	CrankManager.stop_run()

	get_tree().change_scene_to_file("res://Scènes/main_menu.tscn")
