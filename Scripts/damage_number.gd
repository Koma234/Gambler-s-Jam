
extends Control

@onready var label: Label = $Label

@export_category("Animation")
@export var normal_duration: float = 0.9
@export var critical_duration: float = 1.2

@export_category("Appearance")
@export var normal_font_size: int = 27
@export var critical_font_size: int = 40

@export_category("Colors")
@export var enemy_color: Color = Color("#FF647C")
@export var player_color: Color = Color("#35E8FF")

var animation_tween: Tween


func _ready() -> void:
	add_to_group("damage_numbers")
	visible = SettingsManager.show_damage_numbers


func setup(damage: int, critical: bool = false, is_player: bool = false) -> void:
	if not SettingsManager.show_damage_numbers:
		queue_free()
		return

	# Couleur selon la cible
	label.add_theme_color_override(
		"font_color",
		player_color if is_player else enemy_color
	)

	label.text = str(damage)

	# Taille
	label.add_theme_font_size_override(
		"font_size",
		critical_font_size if critical else normal_font_size
	)

	# Contour
	label.add_theme_color_override(
		"font_outline_color",
		Color("#101528")
	)

	label.add_theme_constant_override(
		"outline_size",
		6 if critical else 4
	)

	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	label.position = Vector2(-60, -25)
	label.size = Vector2(120, 50)

	# État initial
	scale = Vector2(0.2, 0.2)
	modulate = Color.WHITE
	modulate.a = 0.0

	rotation = randf_range(-0.06, 0.06)

	play_animation(critical)


func play_animation(critical: bool) -> void:
	var duration := critical_duration if critical else normal_duration

	var start_position := position

	var horizontal := randf_range(-25.0, 25.0)
	var height := 95.0 if critical else 70.0

	var destination := start_position + Vector2(horizontal, -height)

	var control := start_position + Vector2(
		horizontal * 0.5,
		-height * 0.85
	)

	animation_tween = create_tween()

	# Apparition
	animation_tween.set_parallel(true)

	animation_tween.tween_property(
		self,
		"modulate:a",
		1.0,
		0.08
	)

	animation_tween.tween_property(
		self,
		"scale",
		Vector2.ONE * (1.5 if critical else 1.25),
		0.18
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Déplacement
	animation_tween.tween_method(
		func(t: float):
			position = _bezier(start_position, control, destination, t),
		0.0,
		1.0,
		duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	# Rotation légère
	animation_tween.tween_property(
		self,
		"rotation",
		rotation + randf_range(-0.10, 0.10),
		duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# Fin de l'apparition
	animation_tween.set_parallel(false)

	animation_tween.tween_property(
		self,
		"scale",
		Vector2.ONE * (1.15 if critical else 1.0),
		0.12
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Disparition
	animation_tween.tween_property(
		self,
		"modulate:a",
		0.0,
		0.25
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	animation_tween.tween_callback(queue_free)


func _bezier(
	start: Vector2,
	control: Vector2,
	finish: Vector2,
	t: float
) -> Vector2:

	var inverse := 1.0 - t

	return (
		inverse * inverse * start
		+ 2.0 * inverse * t * control
		+ t * t * finish
	)
