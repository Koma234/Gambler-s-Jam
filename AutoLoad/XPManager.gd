
extends Node

signal xp_changed(current_xp: int, required_xp: int)
signal level_up(new_level: int)

var current_xp: int = 0
var current_level: int = 1

var xp_to_next_level: int = 100
var xp_multiplier: float = 1.2


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_SPACE:
				gain_level()


func add_xp(amount: int) -> void:
	if amount <= 0:
		return

	var final_amount := maxi(
		1,
		roundi(amount * PlayerStats.xp_gain_multiplier)
	)

	current_xp += final_amount

	while current_xp >= xp_to_next_level:
		current_xp -= xp_to_next_level
		_advance_level()

	xp_changed.emit(current_xp, xp_to_next_level)


func gain_level() -> void:
	current_xp = 0
	_advance_level()

	xp_changed.emit(current_xp, xp_to_next_level)


func _advance_level() -> void:
	current_level += 1

	xp_to_next_level = int(ceil(
		xp_to_next_level * xp_multiplier
	))

	level_up.emit(current_level)

func reset_run() -> void:
	current_xp = 0
	current_level = 1
	xp_to_next_level = 100
	xp_multiplier = 1.2
