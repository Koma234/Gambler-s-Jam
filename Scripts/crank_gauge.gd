
extends Control

@onready var liquid: ColorRect = $GaugeFrame/Liquid
@onready var level_label: Label = $LevelLabel
@onready var crank_label: Label = $CrankLabel

const MAX_CRANK: float = 11.0

var crank_value: float = 0.0
var target_value: float = 0.0
var fill_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	CrankManager.combo_changed.connect(_on_combo_changed)

	add_to_group("crank_gauge")
	CrankManager.crank_changed.connect(set_crank)

	level_label.text = "00 / 11"
	crank_label.text = "CRANK"

	_update_shader()


func set_crank(value: float) -> void:
	target_value = clampf(value, 0.0, MAX_CRANK)

	if fill_tween:
		fill_tween.kill()

	fill_tween = create_tween()

	fill_tween.tween_method(
		_update_crank,
		crank_value,
		target_value,
		0.65
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _update_crank(value: float) -> void:
	crank_value = value

	level_label.text = "%02d / 11" % int(round(crank_value))

	_update_shader()



func _update_shader() -> void:
	var fill := crank_value / MAX_CRANK

	var liquid_material := liquid.material as ShaderMaterial
	var shine := $GaugeFrame/Shine
	var border := $GaugeFrame/Border

	var shine_material := shine.material as ShaderMaterial
	var border_material := border.material as ShaderMaterial

	if liquid_material:
		liquid_material.set_shader_parameter(
			"fill_amount",
			fill
		)

		liquid_material.set_shader_parameter(
			"glow_strength",
			1.0 + fill * 2.0
		)

	if shine_material:
		shine_material.set_shader_parameter(
			"shine_intensity",
			1.0 + fill * 0.8
		)

	if border_material:
		border_material.set_shader_parameter(
			"glow_intensity",
			1.0 + fill * 2.0
		)

		border_material.set_shader_parameter(
			"animation_speed",
			0.8 + fill * 2.0
		)

	if crank_value >= MAX_CRANK:
		crank_label.text = "CRANKED TO 11"
	elif CrankManager.combo > 0:
		crank_label.text = "COMBO x%.1f" % CrankManager.get_combo_multiplier()
	else:
		crank_label.text = "CRANK"

	level_label.text = "%02d / 11" % int(round(crank_value))


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_up"):
		set_crank(minf(target_value + 1.0, MAX_CRANK))

	if event.is_action_pressed("ui_down"):
		set_crank(maxf(target_value - 1.0, 0.0))

func _on_combo_changed(combo: int, multiplier: float) -> void:
	if combo <= 0:
		crank_label.text = "CRANK"
	else:
		crank_label.text = "COMBO x%.1f" % multiplier
