
extends Control

signal selected(card_id: String)

@onready var card_group: CanvasGroup = $CardGroup

@onready var background: ColorRect = $CardGroup/Background
@onready var upgrade_icon: TextureRect = $CardGroup/ArtFrame/Art
@onready var card_frame: TextureRect = $CardGroup/CardFrame

@onready var header: HBoxContainer = $CardGroup/Content/Header
@onready var rarity_label: Label = $CardGroup/Content/Header/RarityLabel
@onready var icon_label: Label = $CardGroup/Content/Header/IconLabel

@onready var title_label: Label = $CardGroup/MarginContainer2/Title
@onready var description_label: Label = $CardGroup/MarginContainer/Description

@export_category("Card Tilt")
@export var max_tilt: float = 8.0
@export var tilt_smoothness: float = 12.0
@export var tilt_return_speed: float = 8.0


var holographic_material: ShaderMaterial
var burn_material: ShaderMaterial


var card_data: Dictionary = {}


var hovered: bool = false
var locked: bool = false

var target_rotation: Vector2 = Vector2.ZERO
var current_rotation: Vector2 = Vector2.ZERO


var target_tilt: float = 0.0
var current_tilt: float = 0.0

var hover_tween: Tween

func _ready() -> void:
	$Level_up.play()
	$Music.play()
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP

	custom_minimum_size = Vector2(270, 420)

	card_frame.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	background.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)

	card_frame.position = Vector2.ZERO
	card_frame.size = Vector2(270, 420)

	background.position = Vector2.ZERO
	background.size = Vector2(270, 420)

	resized.connect(_update_pivot)

	_setup_materials()
	_ignore_children_mouse(card_group)

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

	pivot_offset = custom_minimum_size / 2.0

	scale = Vector2(0.85, 0.85)
	modulate.a = 0.0

	var intro := create_tween()
	intro.set_parallel(true)

	intro.tween_property(
		self, "scale", Vector2.ONE, 0.4
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	intro.tween_property(
		self, "modulate:a", 1.0, 0.35
	)

func _setup_materials() -> void:

	if card_group.material:
		card_group.material = card_group.material.duplicate()

	burn_material = card_group.material as ShaderMaterial

	if background.material:
		background.material = background.material.duplicate()

	holographic_material = background.material as ShaderMaterial

	if burn_material:
		burn_material.set_shader_parameter(
			"dissolve_value",
			1.0
		)

	if holographic_material:
		holographic_material.set_shader_parameter(
			"hover_amount",
			0.0
		)


func _sync_card_size() -> void:
	if not is_node_ready():
		return

	card_group.position = Vector2.ZERO

	background.position = Vector2.ZERO
	background.size = size

	card_frame.position = Vector2.ZERO
	card_frame.size = size


func _update_pivot() -> void:
	pivot_offset = size / 2.0


func _ignore_children_mouse(node: Node) -> void:
	for child in node.get_children():

		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE

		_ignore_children_mouse(child)



func set_data(data: Dictionary) -> void:

	card_data = data

	var rarity: String = data.get("rarity", "Commun")
	var rarity_color: Color = data.get("color", Color.CYAN)

	title_label.text = data.get("name", "Amélioration")
	description_label.text = data.get("description", "")

	rarity_label.text = rarity.to_upper()
	icon_label.text = _get_rarity_icon(rarity)

	rarity_label.add_theme_color_override(
		"font_color",
		rarity_color
	)

	icon_label.add_theme_color_override(
		"font_color",
		rarity_color
	)

	upgrade_icon.texture = data.get("icon", null)

	if burn_material:
		burn_material.set_shader_parameter(
			"burn_color",
			rarity_color
		)



func _get_rarity_icon(rarity: String) -> String:

	match rarity:
		"Common":
			return ""

		"Uncommon":
			return ""

		"Rare":
			return ""

		"Epic":
			return ""

		"Legendary":
			return ""

	return ""

func _process(delta: float) -> void:

	if hovered and not locked:

		var local_mouse := get_local_mouse_position()

		var mouse_offset := Vector2(
			(local_mouse.x / maxf(size.x, 1.0) - 0.5) * 2.0,
			(local_mouse.y / maxf(size.y, 1.0) - 0.5) * 2.0
		)

		target_tilt = -mouse_offset.x * max_tilt

		if holographic_material:
			holographic_material.set_shader_parameter(
				"mouse_screen_pos",
				mouse_offset * 270.0
			)

			holographic_material.set_shader_parameter(
				"hovering",
				1.0
			)

	else:
		target_tilt = 0.0

		if holographic_material:
			holographic_material.set_shader_parameter(
				"hovering",
				0.0
			)

	var smooth_speed := tilt_smoothness if hovered else tilt_return_speed

	current_tilt = lerpf(
		current_tilt,
		target_tilt,
		1.0 - exp(-smooth_speed * delta)
	)

	rotation_degrees = current_tilt

func _on_mouse_entered() -> void:
	if locked:
		return

	hovered = true
	z_index = 5

	if hover_tween:
		hover_tween.kill()

	hover_tween = create_tween()

	hover_tween.tween_property(
		self,
		"scale",
		Vector2(1.07, 1.07),
		0.2
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_mouse_exited() -> void:
	hovered = false
	target_tilt = 0.0

	if locked:
		return

	z_index = 0

	if hover_tween:
		hover_tween.kill()

	hover_tween = create_tween()

	hover_tween.set_parallel(true)

	hover_tween.tween_property(
		self,
		"scale",
		Vector2.ONE,
		0.25
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _gui_input(event: InputEvent) -> void:

	if locked:
		return

	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:

			locked = true

			selected.emit(
				card_data.get("id", "")
			)

			accept_event()
			$Music.stop()

func play_selected() -> void:
	$Card_selected.play()

	locked = true
	hovered = false

	mouse_filter = Control.MOUSE_FILTER_IGNORE

	z_index = 20

	if hover_tween:
		hover_tween.kill()

	var tween := create_tween()
	tween.set_parallel(true)

	tween.tween_property(
		self,
		"scale",
		Vector2(1.22, 1.22),
		0.45
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	tween.tween_property(
		self,
		"position:y",
		position.y - 20.0,
		0.4
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func play_rejected() -> void:
	$Burning.play()

	locked = true
	hovered = false

	mouse_filter = Control.MOUSE_FILTER_IGNORE

	if hover_tween:
		hover_tween.kill()

	# Désactivation de l'holographie
	if holographic_material:
		holographic_material.set_shader_parameter(
			"hover_amount",
			0.0
		)

	var tween := create_tween()
	tween.set_parallel(true)
	
	if burn_material:

		tween.tween_method(
			func(value: float):
				burn_material.set_shader_parameter(
					"dissolve_value",
					value
				),
			1.0,
			0.0,
			0.8
		)

	tween.tween_property(
		self,
		"scale",
		Vector2(0.85, 0.85),
		0.8
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	tween.chain().tween_property(
		self,
		"modulate:a",
		0.0,
		0.15
	)

	tween.chain().tween_callback(queue_free)
