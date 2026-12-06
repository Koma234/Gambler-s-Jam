
extends ProgressBar

var bar_tween: Tween


func _ready() -> void:
	show_percentage = false
	
	add_to_group("xp_bar")
	pivot_offset = size / 2.0

	# Masquer le remplissage classique
	add_theme_stylebox_override(
		"fill",
		StyleBoxEmpty.new()
	)

	# Connexion aux signaux
	XpManager.xp_changed.connect(_on_xp_changed)

	# Initialisation
	min_value = 0
	max_value = XpManager.xp_to_next_level
	value = XpManager.current_xp

	update_shader(
		XpManager.current_xp,
		XpManager.xp_to_next_level
	)


func _on_xp_changed(current_xp: int, required_xp: int) -> void:
	max_value = required_xp
	value = current_xp

	update_shader(current_xp, required_xp)
	play_xp_effect()

func update_shader(current_xp: int, required_xp: int) -> void:
	var shader_material := material as ShaderMaterial

	if not shader_material:
		push_warning("XPBar : aucun ShaderMaterial trouvé !")
		return

	if required_xp <= 0:
		return

	var target_progress := clampf(
		float(current_xp) / float(required_xp),
		0.0,
		1.0
	)

	if bar_tween and bar_tween.is_running():
		bar_tween.kill()

	var current_progress: float = shader_material.get_shader_parameter("progress")

	bar_tween = create_tween()
	bar_tween.set_trans(Tween.TRANS_CUBIC)
	bar_tween.set_ease(Tween.EASE_OUT)

	bar_tween.tween_method(
		func(progress: float):
			shader_material.set_shader_parameter("progress", progress),
		current_progress,
		target_progress,
		0.4
	)

func play_xp_effect() -> void:
	var tween := create_tween()

	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)

	scale = Vector2.ONE

	tween.tween_property(
		self,
		"scale",
		Vector2(1.12, 1.12),
		0.12
	)

	tween.tween_property(
		self,
		"scale",
		Vector2.ONE,
		0.2
	)
