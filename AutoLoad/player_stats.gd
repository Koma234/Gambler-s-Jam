
extends Node

signal health_changed(current_health: int, max_health: int)
signal stats_changed
signal player_died

# ==========================================
# SANTE
# ==========================================

var max_health: int = 100
var current_health: int = 100
var dead: bool = false

var omnivampirism: float = 0.0
var omnivampirism_remainder: float = 0.0

# ==========================================
# COMBAT
# ==========================================

var damage_multiplier: float = 1.0
var fire_rate_multiplier: float = 1.0
var attack_range_bonus: float = 0.0

var projectile_count: int = 1
var projectile_spread_degrees: float = 18.0

var bullet_ricochet_count: int = 0
var bullet_pierce_count: int = 0

# ==========================================
# DEPLACEMENT
# ==========================================

var move_speed_multiplier: float = 1.0

# ==========================================
# EXPERIENCE
# ==========================================

var xp_gain_multiplier: float = 1.0
var xp_pickup_range_multiplier: float = 1.0

@export var base_xp_pickup_radius: float = 70.0

# ==========================================
# INITIALISATION
# ==========================================

func _ready() -> void:
	emit_health()
	stats_changed.emit()


func reset_stats() -> void:
	max_health = 100
	current_health = max_health
	dead = false

	damage_multiplier = 1.0
	fire_rate_multiplier = 1.0
	attack_range_bonus = 0.0

	projectile_count = 1
	projectile_spread_degrees = 18.0

	bullet_ricochet_count = 0
	bullet_pierce_count = 0

	move_speed_multiplier = 1.0

	xp_gain_multiplier = 1.0
	xp_pickup_range_multiplier = 1.0

	omnivampirism = 0.0
	omnivampirism_remainder = 0.0

	emit_health()
	stats_changed.emit()


# ==========================================
# SANTE
# ==========================================

func emit_health() -> void:
	health_changed.emit(current_health, max_health)


func take_damage(amount: int) -> void:
	if amount <= 0 or dead:
		return

	current_health = maxi(0, current_health - amount)
	health_changed.emit(current_health, max_health)

	if current_health <= 0:
		dead = true
		player_died.emit()


func heal(amount: int) -> void:
	if amount <= 0 or current_health <= 0:
		return

	current_health = mini(max_health, current_health + amount)
	emit_health()


func is_dead() -> bool:
	return current_health <= 0


# ==========================================
# OMNIVAMPIRISME
# ==========================================

func apply_omnivampirism(damage_dealt: int) -> void:
	if dead or damage_dealt <= 0 or omnivampirism <= 0.0:
		return

	omnivampirism_remainder += damage_dealt * omnivampirism

	var healing := int(omnivampirism_remainder)

	if healing > 0:
		omnivampirism_remainder -= healing
		heal(healing)


# ==========================================
# AMELIORATIONS
# ==========================================

func apply_upgrade(stat: String, amount: float) -> void:
	if dead or amount <= 0.0:
		return

	match stat:

		"max_health":
			var bonus := int(amount)
			max_health += bonus
			current_health = mini(current_health + bonus, max_health)
			emit_health()

		"damage":
			damage_multiplier += amount

		"fire_rate":
			fire_rate_multiplier += amount

		"speed":
			move_speed_multiplier += amount

		"attack_range":
			attack_range_bonus += amount

		"xp_gain":
			xp_gain_multiplier += amount

		"xp_pickup":
			xp_pickup_range_multiplier += amount

		"projectile_count":
			projectile_count += int(amount)

		"ricochet":
			bullet_ricochet_count += int(amount)

		"pierce":
			bullet_pierce_count += int(amount)

		"omnivampirism":
			omnivampirism = minf(omnivampirism + amount, 0.50)

		_:
			push_warning("Statistique inconnue : " + stat)
			return

	stats_changed.emit()

	print("UPGRADE : ", stat, " +", amount)
	print_stats()


# ==========================================
# VALEURS CALCULEES
# ==========================================

func get_xp_pickup_radius() -> float:
	return base_xp_pickup_radius * xp_pickup_range_multiplier


# ==========================================
# DEBUG
# ==========================================

func print_stats() -> void:
	print("--- PLAYER STATS ---")
	print("PV : ", current_health, " / ", max_health)
	print("Dégâts : x", damage_multiplier)
	print("Cadence : x", fire_rate_multiplier)
	print("Vitesse : x", move_speed_multiplier)
	print("Portée : +", attack_range_bonus)
	print("XP : x", xp_gain_multiplier)
	print("Aimant XP : ", get_xp_pickup_radius())
	print("Projectiles : ", projectile_count)
	print("Ricochets : ", bullet_ricochet_count)
	print("Transpercements : ", bullet_pierce_count)
	print("Omnivampirisme : ", omnivampirism * 100.0, "%")
	print("--------------------")


func debug_movement() -> void:
	print("Vitesse multiplicateur : ", move_speed_multiplier)
