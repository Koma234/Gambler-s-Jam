
extends ColorRect

signal effect_finished

@export_category("Shockwave")
@export_range(0.1, 3.0) var duration: float = 0.7
@export var follow_player: bool = true

var shockwave_tween: Tween
var shader_material: ShaderMaterial
var is_playing: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# L'effet doit continuer même si le jeu est en pause.
	process_mode = Node.PROCESS_MODE_ALWAYS

	shader_material = material as ShaderMaterial

	if shader_material == null:
		push_error("Shockwave : ShaderMaterial manquant sur le ColorRect !")
		return

	visible = false
	shader_material.set_shader_parameter("progress", 0.0)

	# Vérifie le nom exact de ton Autoload.
	if not XpManager.level_up.is_connected(_on_level_up):
		XpManager.level_up.connect(_on_level_up)


func _exit_tree() -> void:
	if is_instance_valid(XpManager):
		if XpManager.level_up.is_connected(_on_level_up):
			XpManager.level_up.disconnect(_on_level_up)

	if shockwave_tween and shockwave_tween.is_running():
		shockwave_tween.kill()


func _on_level_up(_new_level: int) -> void:
	play_shockwave()


func play_shockwave() -> void:
	if shader_material == null:
		return

	if shockwave_tween and shockwave_tween.is_running():
		shockwave_tween.kill()

	var center := Vector2(0.5, 0.5)

	if follow_player:
		var player := get_tree().get_first_node_in_group("player") as Node2D

		if is_instance_valid(player):
			var viewport_size := get_viewport_rect().size

			if viewport_size.x > 0.0 and viewport_size.y > 0.0:
				var screen_position := (
					get_viewport().get_canvas_transform()
					* player.global_position
				)

				center = screen_position / viewport_size
				center = center.clamp(Vector2.ZERO, Vector2.ONE)

	shader_material.set_shader_parameter("center", center)
	shader_material.set_shader_parameter("progress", 0.0)

	visible = true
	is_playing = true

	shockwave_tween = create_tween()
	shockwave_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	shockwave_tween.set_trans(Tween.TRANS_CUBIC)
	shockwave_tween.set_ease(Tween.EASE_OUT)

	shockwave_tween.tween_method(
		_set_progress,
		0.0,
		1.0,
		maxf(duration, 0.1)
	)

	shockwave_tween.tween_callback(_finish_effect)


func _set_progress(value: float) -> void:
	if is_instance_valid(shader_material):
		shader_material.set_shader_parameter("progress", value)


func _finish_effect() -> void:
	visible = false
	is_playing = false

	effect_finished.emit()
