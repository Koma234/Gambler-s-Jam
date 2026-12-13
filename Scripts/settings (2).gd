
extends Control

var waiting_for_key: String = ""

@onready var fps_check: CheckButton = $Background/MainContainer/SettingsPanel/MainVBox/GameplaySection/ShowFPS/CheckButton
@onready var damage_check: CheckButton = $Background/MainContainer/SettingsPanel/MainVBox/GameplaySection/ShowDamageNumbers/CheckButton

@onready var master_slider: HSlider = $Background/MainContainer/SettingsPanel/MainVBox/AudioSection/MasterVolume/HSlider
@onready var music_slider: HSlider = $Background/MainContainer/SettingsPanel/MainVBox/AudioSection/MusicVolume/HSlider
@onready var sfx_slider: HSlider = $Background/MainContainer/SettingsPanel/MainVBox/AudioSection/SFXVolume/HSlider

@onready var vsync_check: CheckButton = $Background/MainContainer/SettingsPanel/MainVBox/VideoSection/VSync/CheckButton

@onready var up_button: Button = $Background/MainContainer/SettingsPanel/MainVBox/ControlsSection/MoveUp/Button
@onready var down_button: Button = $Background/MainContainer/SettingsPanel/MainVBox/ControlsSection/MoveDown/Button
@onready var left_button: Button = $Background/MainContainer/SettingsPanel/MainVBox/ControlsSection/MoveLeft/Button
@onready var right_button: Button = $Background/MainContainer/SettingsPanel/MainVBox/ControlsSection/MoveRight/Button
@onready var pause_button: Button = $Background/MainContainer/SettingsPanel/MainVBox/ControlsSection/Pause/Button

@onready var reset_button: Button = $Background/MainContainer/SettingsPanel/MainVBox/Footer/ResetButton
@onready var apply_button: Button = $Background/MainContainer/SettingsPanel/MainVBox/Footer/ApplyButton
@onready var close_button: Button = $Background/MainContainer/SettingsPanel/MainVBox/Header/CloseButton


func _ready() -> void:
	# Connexion des boutons
	fps_check.toggled.connect(_on_fps_toggled)
	damage_check.toggled.connect(_on_damage_toggled)

	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)

	vsync_check.toggled.connect(_on_vsync_toggled)

	up_button.pressed.connect(_on_rebind_pressed.bind("up"))
	down_button.pressed.connect(_on_rebind_pressed.bind("down"))
	left_button.pressed.connect(_on_rebind_pressed.bind("left"))
	right_button.pressed.connect(_on_rebind_pressed.bind("right"))
	pause_button.pressed.connect(_on_rebind_pressed.bind("pause"))
	
	reset_button.pressed.connect(_on_reset_pressed)
	apply_button.pressed.connect(_on_apply_pressed)
	close_button.pressed.connect(_on_close_pressed)

	load_ui()


# =====================================
# CHARGEMENT DE L'INTERFACE
# =====================================

func load_ui() -> void:
	fps_check.set_pressed_no_signal(SettingsManager.show_fps)
	damage_check.set_pressed_no_signal(SettingsManager.show_damage_numbers)

	master_slider.set_value_no_signal(SettingsManager.master_volume)
	music_slider.set_value_no_signal(SettingsManager.music_volume)
	sfx_slider.set_value_no_signal(SettingsManager.sfx_volume)

	vsync_check.set_pressed_no_signal(SettingsManager.vsync_enabled)

	update_key_buttons()


func update_key_buttons() -> void:
	up_button.text = OS.get_keycode_string(SettingsManager.key_bindings["up"])
	down_button.text = OS.get_keycode_string(SettingsManager.key_bindings["down"])
	left_button.text = OS.get_keycode_string(SettingsManager.key_bindings["left"])
	right_button.text = OS.get_keycode_string(SettingsManager.key_bindings["right"])
	pause_button.text = OS.get_keycode_string(SettingsManager.key_bindings["pause"])


# =====================================
# GAMEPLAY
# =====================================

func _on_fps_toggled(value: bool) -> void:
	SettingsManager.show_fps = value
	SettingsManager.apply_settings()


func _on_damage_toggled(value: bool) -> void:
	SettingsManager.show_damage_numbers = value
	SettingsManager.apply_settings()


# =====================================
# AUDIO
# =====================================

func _on_master_changed(value: float) -> void:
	SettingsManager.master_volume = value
	SettingsManager.apply_settings()


func _on_music_changed(value: float) -> void:
	SettingsManager.music_volume = value
	SettingsManager.apply_settings()


func _on_sfx_changed(value: float) -> void:
	SettingsManager.sfx_volume = value
	SettingsManager.apply_settings()


# =====================================
# VIDEO
# =====================================

func _on_vsync_toggled(value: bool) -> void:
	SettingsManager.vsync_enabled = value
	SettingsManager.apply_settings()


# =====================================
# RECONFIGURATION DES TOUCHES
# =====================================

func _on_rebind_pressed(action: String) -> void:
	waiting_for_key = action

	match action:
		"up":
			up_button.text = "Press a key..."
		"down":
			down_button.text = "Press a key..."
		"left":
			left_button.text = "Press a key..."
		"right":
			right_button.text = "Press a key..."
		"pause":
			pause_button.text = "Press a key..."


func _input(event: InputEvent) -> void:
	if waiting_for_key == "":
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			waiting_for_key = ""
			update_key_buttons()
			return

		var keycode := int(event.physical_keycode)

		if keycode == 0:
			keycode = int(event.keycode)

		SettingsManager.change_key(waiting_for_key, keycode)

		waiting_for_key = ""
		update_key_buttons()

		get_viewport().set_input_as_handled()


# =====================================
# RESET / APPLY / FERMETURE
# =====================================

func _on_reset_pressed() -> void:
	SettingsManager.reset_defaults()
	load_ui()


func _on_apply_pressed() -> void:
	SettingsManager.apply_settings()
	SettingsManager.save_settings()


func _on_close_pressed() -> void:
	waiting_for_key = ""
	visible = false

func open_menu() -> void:
	load_ui()
	visible = true
