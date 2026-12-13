
extends Button

@export_category("Apparition")
@export var entrance_delay: float = 0.55
@export var entrance_duration: float = 0.7
@export var entrance_scale: float = 0.75

@export_category("Survol")
@export var hover_scale: float = 1.08
@export var hover_duration: float = 0.22
@export var hover_offset: float = 8.0

@export_category("Clic")
@export var pressed_scale: float = 0.94
@export var pressed_duration: float = 0.1

@export_category("Couleurs")
@export var normal_color: Color = Color.WHITE
@export var hover_color: Color = Color(0.4, 0.9, 1.0, 1.0)

var animation_tween: Tween
var original_position: Vector2
var original_scale: Vector2


func _ready() -> void:
	original_position = position
	original_scale = scale

	pivot_offset = size / 2.0

	modulate.a = 0.0
	scale = original_scale * entrance_scale
	position.y += hover_offset

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)

	await get_tree().create_timer(entrance_delay).timeout
	play_entrance()


func play_entrance() -> void:
	visible = true

	var tween := create_tween()
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(self, "modulate:a", 1.0, entrance_duration)
	tween.tween_property(self, "scale", original_scale, entrance_duration)
	tween.tween_property(self, "position", original_position, entrance_duration)


func _on_mouse_entered() -> void:
	$"../../Pop".pitch_scale = randf_range(0.9, 1.1)
	$"../../Pop".play()
	animate_button(
		original_scale * hover_scale,
		original_position + Vector2(0, -hover_offset),
		hover_color,
		hover_duration
	)


func _on_mouse_exited() -> void:
	animate_button(
		original_scale,
		original_position,
		normal_color,
		hover_duration
	)


func _on_button_down() -> void:
	animate_button(
		original_scale * pressed_scale,
		position,
		hover_color,
		pressed_duration
	)


func _on_button_up() -> void:
	if is_hovered():
		_on_mouse_entered()
	else:
		_on_mouse_exited()


func animate_button(
	target_scale: Vector2,
	target_position: Vector2,
	target_color: Color,
	duration: float
) -> void:
	if animation_tween and animation_tween.is_running():
		animation_tween.kill()

	animation_tween = create_tween()
	animation_tween.set_parallel(true)
	animation_tween.set_trans(Tween.TRANS_CUBIC)
	animation_tween.set_ease(Tween.EASE_OUT)

	animation_tween.tween_property(self, "scale", target_scale, duration)
	animation_tween.tween_property(self, "position", target_position, duration)
	animation_tween.tween_property(self, "modulate", target_color, duration)
