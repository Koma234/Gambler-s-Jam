
extends Control

@onready var label: Label = $Label

# Apparence
@export var normal_duration: float = 1.15
@export var critical_duration: float = 1.45

# Couleurs aléatoires
var damage_colors: Array[Color] = [
	Color("#35E8FF"), # Cyan
	Color("#FF4FD8"), # Rose
	Color("#A879FF"), # Violet
	Color("#65FF9B"), # Vert
	Color("#FFB347"), # Orange
	Color("#FFFFFF"), # Blanc
	Color("#FF647C"), # Rouge
	Color("#65A7FF")  # Bleu
]

var animation_tween: Tween


func setup(damage: int, critical: bool = false) -> void:

	# Couleur aléatoire pour chaque apparition
	var chosen_color: Color = damage_colors.pick_random()

	# Taille
	var font_size := 27 if not critical else 40

	label.text = str(damage)

	label.add_theme_font_size_override(
		"font_size",
		font_size
	)

	label.add_theme_color_override(
		"font_color",
		chosen_color
	)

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

	# Apparition
	scale = Vector2(0.15, 0.15)
	modulate = Color(1, 1, 1, 0)

	rotation = randf_range(-0.08, 0.08)

	play_animation(critical)


func play_animation(critical: bool) -> void:

	var duration := critical_duration if critical else normal_duration

	var start_position := position

	var horizontal := randf_range(-40.0, 40.0)
	var height := 105.0 if critical else 75.0

	var destination := start_position + Vector2(
		horizontal,
		-height
	)

	var control := start_position + Vector2(
		horizontal * 0.5 + randf_range(-20.0, 20.0),
		-height * 0.8
	)

	# Une seule timeline pour l'animation
	animation_tween = create_tween()

	# Apparition explosive
	animation_tween.tween_property(
		self,
		"modulate:a",
		1.0,
		0.10
	)

	animation_tween.parallel().tween_property(
		self,
		"scale",
		Vector2.ONE * (1.45 if critical else 1.2),
		0.16
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Retour à une taille naturelle
	animation_tween.tween_property(
		self,
		"scale",
		Vector2.ONE * (1.0 if not critical else 1.15),
		0.16
	).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

	# Déplacement en courbe
	animation_tween.parallel().tween_method(
		func(t: float):
			position = _bezier(
				start_position,
				control,
				destination,
				t
			),
		0.0,
		1.0,
		duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	# Rotation légère
	animation_tween.parallel().tween_property(
		self,
		"rotation",
		rotation + randf_range(-0.12, 0.12),
		duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# Disparition progressive
	animation_tween.tween_interval(duration * 0.55)

	animation_tween.tween_property(
		self,
		"modulate:a",
		0.0,
		duration * 0.45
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
