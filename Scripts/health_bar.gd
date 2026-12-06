
extends ProgressBar

@onready var damage_bar: ProgressBar = $DamageBar
@onready var hp_label: Label = $HPLabel

@export_category("Animation")
@export var health_duration: float = 0.25
@export var damage_delay: float = 0.35
@export var damage_duration: float = 0.65
@export var damage_flash_duration: float = 0.2

@export_category("Red Neon")
@export var health_color: Color = Color("#c00029")
@export var damage_color: Color = Color("#681020")
@export var background_color: Color = Color("#200811")

var health_tween: Tween
var damage_tween: Tween
var flash_tween: Tween
var label_tween: Tween
var low_health_tween: Tween

var previous_health: float = 0.0
var low_health_pulse: bool = false


func _ready() -> void:
	show_percentage = false
	damage_bar.show_percentage = false

	damage_bar.z_index = -1

	setup_bar_style(self, health_color, background_color)
	setup_bar_style(damage_bar, damage_color, background_color)

	# Connexion au système centralisé.
	if not PlayerStats.health_changed.is_connected(_on_health_changed):
		PlayerStats.health_changed.connect(_on_health_changed)

	# Initialisation avec les vraies valeurs.
	max_value = PlayerStats.max_health
	value = PlayerStats.current_health

	damage_bar.max_value = PlayerStats.max_health
	damage_bar.value = PlayerStats.current_health

	previous_health = PlayerStats.current_health

	hp_label.add_theme_color_override(
		"font_shadow_color",
		Color("#e70033")
	)

	hp_label.add_theme_constant_override("shadow_offset_x", 0)
	hp_label.add_theme_constant_override("shadow_offset_y", 0)
	hp_label.add_theme_constant_override("shadow_outline_size", 8)

	update_label()
	update_low_health_effect()


func _exit_tree() -> void:
	if PlayerStats.health_changed.is_connected(_on_health_changed):
		PlayerStats.health_changed.disconnect(_on_health_changed)


func setup_bar_style(
	bar: ProgressBar,
	fill_color: Color,
	bg_color: Color
) -> void:
	var background := StyleBoxFlat.new()
	background.bg_color = bg_color
	background.set_corner_radius_all(5)

	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(5)

	fill.shadow_color = fill_color
	fill.shadow_size = 8
	fill.shadow_offset = Vector2.ZERO

	bar.add_theme_stylebox_override("background", background)
	bar.add_theme_stylebox_override("fill", fill)


func _on_health_changed(
	current_health: int,
	new_max_health: int
) -> void:

	var took_damage := current_health < previous_health
	var got_healed := current_health > previous_health

	# Actualisation des maxima.
	max_value = new_max_health
	damage_bar.max_value = new_max_health

	# Arrêt des anciennes animations.
	if health_tween and health_tween.is_running():
		health_tween.kill()

	if damage_tween and damage_tween.is_running():
		damage_tween.kill()

	# Animation principale.
	health_tween = create_tween()
	health_tween.set_trans(Tween.TRANS_CUBIC)
	health_tween.set_ease(Tween.EASE_OUT)

	health_tween.tween_method(
		update_health_value,
		value,
		current_health,
		health_duration
	)

	if took_damage:
		play_damage_effect()

		damage_tween = create_tween()
		damage_tween.tween_interval(damage_delay)

		damage_tween.tween_property(
			damage_bar,
			"value",
			current_health,
			damage_duration
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	elif got_healed:
		damage_tween = create_tween()

		damage_tween.tween_property(
			damage_bar,
			"value",
			current_health,
			health_duration
		).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	else:
		damage_bar.value = current_health

	previous_health = current_health
	update_label()
	update_low_health_effect()


func update_health_value(new_value: float) -> void:
	value = new_value
	update_label()
	update_low_health_effect()


func update_label() -> void:
	if not is_instance_valid(hp_label):
		return

	hp_label.text = "%d / %d HP" % [
		roundi(value),
		roundi(max_value)
	]


func play_damage_effect() -> void:
	if flash_tween and flash_tween.is_running():
		flash_tween.kill()

	self_modulate = Color(0.467, 0.0, 0.11, 1.0)

	flash_tween = create_tween()

	flash_tween.tween_property(
		self,
		"self_modulate",
		Color.WHITE,
		damage_flash_duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	if label_tween and label_tween.is_running():
		label_tween.kill()

	hp_label.scale = Vector2(1.3, 1.3)

	label_tween = create_tween()

	label_tween.tween_property(
		hp_label,
		"scale",
		Vector2.ONE,
		0.25
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func update_low_health_effect() -> void:
	if max_value <= 0:
		return

	if ratio <= 0.25:
		if low_health_pulse:
			return

		low_health_pulse = true

		if low_health_tween and low_health_tween.is_running():
			low_health_tween.kill()

		low_health_tween = create_tween()
		low_health_tween.set_loops()

		low_health_tween.tween_property(
			hp_label,
			"modulate",
			Color(1.0, 0.35, 0.4, 1.0),
			0.45
		)

		low_health_tween.tween_property(
			hp_label,
			"modulate",
			Color.WHITE,
			0.45
		)

	else:
		low_health_pulse = false

		if low_health_tween and low_health_tween.is_running():
			low_health_tween.kill()

		hp_label.modulate = Color.WHITE
