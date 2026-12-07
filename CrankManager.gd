extends Node

signal crank_changed(value: float)
signal difficulty_changed
signal kill_count_changed(total: int)
signal overdrive_started

const MAX_CRANK: float = 11.0
const CRANK_PER_KILL: float = 0.35

var crank_value: float = 0.0
var kill_count: int = 0

var survival_time: float = 0.0
var time_reached_11: float = -1.0

var run_active: bool = false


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
	run_active = true

	crank_changed.emit(crank_value)
	kill_count_changed.emit(kill_count)
	difficulty_changed.emit()


func _process(delta: float) -> void:
	if not run_active:
		return

	survival_time += delta


func register_kill(reward: float = CRANK_PER_KILL) -> void:
	if not run_active:
		return

	kill_count += 1
	kill_count_changed.emit(kill_count)

	var previous_value := crank_value
	crank_value = minf(crank_value + reward, MAX_CRANK)

	if not is_equal_approx(previous_value, crank_value):
		crank_changed.emit(crank_value)
		difficulty_changed.emit()

	if previous_value < MAX_CRANK and crank_value >= MAX_CRANK:
		time_reached_11 = survival_time
		overdrive_started.emit()


# Progression de difficulté : 0 à 11, puis sans limite.
func get_endless_pressure() -> float:
	if time_reached_11 < 0.0:
		return 0.0

	var time_after_11 := survival_time - time_reached_11

	# Un point de pression supplémentaire toutes les 60 secondes.
	return maxf(time_after_11, 0.0) / 60.0


func get_difficulty() -> float:
	return crank_value + get_endless_pressure()


func get_max_enemies() -> int:
	return 8 + int(get_difficulty() * 2.0)


func get_spawn_interval(base_interval: float) -> float:
	var difficulty := get_difficulty()

	return maxf(
		base_interval / (1.0 + difficulty * 0.10),
		0.35
	)


func get_enemy_health_multiplier() -> float:
	return 1.0 + get_difficulty() * 0.10


func get_enemy_speed_multiplier() -> float:
	return 1.0 + get_difficulty() * 0.025
