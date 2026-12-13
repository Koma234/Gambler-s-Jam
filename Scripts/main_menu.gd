extends Control

@onready var settings_menu = $TextureRect/SettingsMenu

func _ready() -> void:
	settings_menu.visible = false
	$Music.play()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _on_play_pressed() -> void:
	$Click.pitch_scale = randf_range(0.9, 1.1)
	$Click.play()
	await $Click.finished
	FunctionLoadingScene.load_screen_to_scene("res://Scènes/game.tscn")

func _on_settings_pressed() -> void:
	$Click.pitch_scale = randf_range(0.9, 1.1)
	$Click.play()
	await $Click.finished
	settings_menu.open_menu()

func _on_quit_pressed() -> void:
	$Click.pitch_scale = randf_range(0.9, 1.1)
	$Click.play()
	await $Click.finished
	get_tree().quit()


func _on_music_finished() -> void:
	$Music.play()
