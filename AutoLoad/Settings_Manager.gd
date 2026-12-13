
extends Node

const SAVE_PATH := "user://settings.cfg"

# Gameplay
var show_fps: bool = true
var show_damage_numbers: bool = true

# Audio (0 à 100)
var master_volume: float = 100.0
var music_volume: float = 80.0
var sfx_volume: float = 80.0

# Vidéo
var vsync_enabled: bool = true

# Touches par défaut : ZQSD
var key_bindings := {
	"up": KEY_Z,
	"down": KEY_S,
	"left": KEY_Q,
	"right": KEY_D,
	"pause": KEY_X
}


func _ready() -> void:
	load_settings()
	apply_settings()


# =====================================
# APPLICATION DES PARAMÈTRES
# =====================================

func apply_settings() -> void:
	# Audio
	set_bus_volume("Master", master_volume)
	set_bus_volume("Music", music_volume)
	set_bus_volume("SFX", sfx_volume)

	# V-Sync
	if vsync_enabled:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

	# Affichage des FPS
	for node in get_tree().get_nodes_in_group("fps_counter"):
		if is_instance_valid(node):
			node.visible = show_fps

	# Affichage des dégâts déjà présents
	for node in get_tree().get_nodes_in_group("damage_numbers"):
		if is_instance_valid(node):
			node.visible = show_damage_numbers


func set_bus_volume(bus_name: String, value: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)

	if bus_index == -1:
		push_warning("Bus audio introuvable : " + bus_name)
		return

	if value <= 0.0:
		AudioServer.set_bus_mute(bus_index, true)
	else:
		AudioServer.set_bus_mute(bus_index, false)
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(value / 100.0))


# =====================================
# CONFIGURATION DES TOUCHES
# =====================================

func change_key(action: String, keycode: int) -> void:
	if not InputMap.has_action(action):
		push_warning("Action inconnue : " + action)
		return

	var event := InputEventKey.new()
	event.physical_keycode = keycode

	InputMap.action_erase_events(action)
	InputMap.action_add_event(action, event)

	key_bindings[action] = keycode


func reset_key_bindings() -> void:
	key_bindings = {
		"up": KEY_Z,
		"down": KEY_S,
		"left": KEY_Q,
		"right": KEY_D,
		"pause": KEY_X
	}

	for action in key_bindings:
		change_key(action, key_bindings[action])


# =====================================
# SAUVEGARDE
# =====================================

func save_settings() -> void:
	var config := ConfigFile.new()

	config.set_value("Gameplay", "show_fps", show_fps)
	config.set_value("Gameplay", "show_damage_numbers", show_damage_numbers)

	config.set_value("Audio", "master", master_volume)
	config.set_value("Audio", "music", music_volume)
	config.set_value("Audio", "sfx", sfx_volume)

	config.set_value("Video", "vsync", vsync_enabled)

	for action in key_bindings:
		config.set_value("Controls", action, key_bindings[action])

	var error := config.save(SAVE_PATH)

	if error != OK:
		push_error("Impossible de sauvegarder les paramètres.")


func load_settings() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)

	if error != OK:
		reset_defaults()
		return

	show_fps = config.get_value("Gameplay", "show_fps", true)
	show_damage_numbers = config.get_value("Gameplay", "show_damage_numbers", true)

	master_volume = config.get_value("Audio", "master", 100.0)
	music_volume = config.get_value("Audio", "music", 80.0)
	sfx_volume = config.get_value("Audio", "sfx", 80.0)

	vsync_enabled = config.get_value("Video", "vsync", true)

	for action in key_bindings:
		var keycode: int = config.get_value("Controls", action, key_bindings[action])
		change_key(action, keycode)


func reset_defaults() -> void:
	show_fps = true
	show_damage_numbers = true

	master_volume = 100.0
	music_volume = 80.0
	sfx_volume = 80.0

	vsync_enabled = true

	reset_key_bindings()
	apply_settings()
