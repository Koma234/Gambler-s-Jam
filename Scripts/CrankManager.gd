
extends Node

signal crank_changed(value: float)
signal difficulty_changed
signal kill_count_changed(total: int)
signal overdrive_started
signal combo_changed(combo: int, multiplier: float)
signal crank_milestone_reached(level: int)
signal overdrive_stage_changed(stage: int)

const MAX_CRANK: float = 11.0
const CRANK_PER_KILL: float = 0.20

const COMBO_DURATION: float = 5.5
const MAX_COMBO: int = 4
const COMBO_BONUS: float = 0.10

var crank_value: float = 0.0
var kill_count: int = 0

var survival_time: float = 0.0
var time_reached_11: float = -1.0

var run_active: bool = false

var combo: int = 0
var combo_timer: float = 0.0

var overdrive_stage: int = 0


func start_run() -> void:
	if run_active:
		return

	run_active = true


func stop_run() -> void:
	run_active = false


func reset_run() -> void:
	crank_value = 0.0
	kill_count = 0
	survival_time = 0.0
	time_reached_11 = -1.0

	combo = 0
	combo_timer = 0.0
	overdrive_stage = 0

	run_active = true

	crank_changed.emit(crank_value)
	kill_count_changed.emit(kill_count)
	combo_changed.emit(combo, 1.0)
	difficulty_changed.emit()


func _process(delta: float) -> void:
	if not run_active:
		return

	survival_time += delta

	# Expiration du combo
	if combo > 0:
		combo_timer -= delta

		if combo_timer <= 0.0:
			reset_combo()

	# Paliers d'Overdrive
	if time_reached_11 >= 0.0:
		var new_stage := int(get_endless_pressure())

		if new_stage > overdrive_stage:
			overdrive_stage = new_stage
			overdrive_stage_changed.emit(overdrive_stage)
			difficulty_changed.emit()


func get_combo_multiplier() -> float:
	return 1.0 + (combo - 1) * COMBO_BONUS if combo > 0 else 1.0


func register_kill(reward: float = CRANK_PER_KILL) -> void:
	if not run_active:
		return

	kill_count += 1
	kill_count_changed.emit(kill_count)

	# Augmentation du combo
	combo = mini(combo + 1, MAX_COMBO)
	combo_timer = COMBO_DURATION

	var multiplier := get_combo_multiplier()
	combo_changed.emit(combo, multiplier)

	# Récompense multipliée par le combo
	var previous_value := crank_value
	crank_value = minf(
		crank_value + reward * multiplier,
		MAX_CRANK
	)

	if not is_equal_approx(previous_value, crank_value):
		crank_changed.emit(crank_value)
		difficulty_changed.emit()

		_check_milestones(previous_value, crank_value)

	# Déclenchement de l'Overdrive
	if previous_value < MAX_CRANK and crank_value >= MAX_CRANK:
		time_reached_11 = survival_time
		overdrive_stage = 0
		overdrive_started.emit()


func reset_combo() -> void:
	if combo == 0:
		return

	combo = 0
	combo_timer = 0.0

	combo_changed.emit(0, 1.0)


func register_player_hit() -> void:
	reset_combo()


func _check_milestones(previous: float, current: float) -> void:
	for milestone in [3, 6, 9, 11]:
		if previous < milestone and current >= milestone:
			crank_milestone_reached.emit(milestone)


# Progression après le niveau 11.
func get_endless_pressure() -> float:
	if time_reached_11 < 0.0:
		return 0.0

	var time_after_11 := survival_time - time_reached_11

	return maxf(time_after_11, 0.0) / 120.0


func get_difficulty() -> float:
	return crank_value + get_endless_pressure()


func get_max_enemies() -> int:
	return 8 + int(get_difficulty() * 0.8)


func get_spawn_interval(base_interval: float) -> float:
	var difficulty := get_difficulty()

	return maxf(
		base_interval / (1.0 + difficulty * 0.05),
		0.8
	)


func get_enemy_health_multiplier() -> float:
	return 1.0 + get_difficulty() * 0.045


func get_enemy_speed_multiplier() -> float:
	return 1.0 + get_difficulty() * 0.012

# =====================================
# RÉCOMPENSES XP
# =====================================

func get_enemy_xp_multiplier() -> float:
	return minf(
		1.0 + get_difficulty() * 0.04,
		2.5
	)


func get_enemy_xp_amount(base_amount: int) -> int:
	return maxi(
		1,
		roundi(base_amount * get_enemy_xp_multiplier())
	)
