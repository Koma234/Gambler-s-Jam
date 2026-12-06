extends Node

signal choices_ready(cards: Array)

var pending_levels: int = 0
var waiting_for_choice: bool = false

var all_cards: Array[Dictionary] = [
	{
		"id": "max_hp",
		"name": "Cœur renforcé",
		"rarity": "Commun",
		"description": "+30 PV maximum",
		"stat": "max_health",
		"amount": 30.0,
		"color": Color("#A5B5C5")
	},

	{
		"id": "damage",
		"name": "Surcharge",
		"rarity": "Rare",
		"description": "+25% de dégâts",
		"stat": "damage",
		"amount": 0.25,
		"color": Color("#479BFF")
	},

	{
		"id": "speed",
		"name": "Survoltage",
		"rarity": "Peu commun",
		"description": "+10% de vitesse",
		"stat": "speed",
		"amount": 0.10,
		"color": Color("#55E58A")
	},

	{
		"id": "max_hp_2",
		"name": "Cœur colossal",
		"rarity": "Épique",
		"description": "+60 PV maximum",
		"stat": "max_health",
		"amount": 60.0,
		"color": Color("#C66AFF")
	},

	{
		"id": "damage_2",
		"name": "Destruction",
		"rarity": "Légendaire",
		"description": "+50% de dégâts",
		"stat": "damage",
		"amount": 0.50,
		"color": Color("#FFC34D")
	},

	{
		"id": "attaque_speed",
		"name": "Surcadence",
		"rarity": "Rare",
		"description": "+25% de cadence de tir",
		"stat": "fire_rate",
		"amount": 0.25,
		"color": Color("#FF6B6B")
	},

	{
		"id": "xp_boost",
		"name": "Réacteur d'expérience",
		"rarity": "Épique",
		"description": "+25% d'XP gagnée",
		"stat": "xp_gain",
		"amount": 0.25,
		"color": Color("#FFD166")
	},

	{
		"id": "range",
		"name": "Visée améliorée",
		"rarity": "Peu commun",
		"description": "+75 de portée",
		"stat": "attack_range",
		"amount": 75.0,
		"color": Color("#55D6FF")
	},

	{
		"id": "magnet",
		"name": "Aimant quantique",
		"rarity": "Rare",
		"description": "+50% de portée de collecte",
		"stat": "xp_pickup",
		"amount": 0.50,
		"color": Color("#55E5D5")
	},

	{
		"id": "double_shot",
		"name": "Double tir",
		"rarity": "Épique",
		"description": "+1 projectile simultané",
		"stat": "projectile_count",
		"amount": 1.0,
		"color": Color("#C66AFF")
	},

	{
		"id": "triple_shot",
		"name": "Triple menace",
		"rarity": "Légendaire",
		"description": "+2 projectiles simultanés",
		"stat": "projectile_count",
		"amount": 2.0,
		"color": Color("#FFC34D")
	}
]



func _ready() -> void:
	XpManager.level_up.connect(_on_level_up)


func _on_level_up(_new_level: int) -> void:
	pending_levels += 1

	if not waiting_for_choice:
		call_deferred("_open_next_offer")


func _open_next_offer() -> void:
	if waiting_for_choice or pending_levels <= 0:
		return

	pending_levels -= 1
	waiting_for_choice = true

	var choices: Array = _draw_cards()

	get_tree().paused = true
	choices_ready.emit(choices)



func choose_upgrade(card_id: String) -> void:
	if not waiting_for_choice:
		return

	for card in all_cards:
		if card["id"] == card_id:
			PlayerStats.apply_upgrade(
				card["stat"],
				float(card["amount"])
			)
			break

	waiting_for_choice = false

	if pending_levels > 0:
		call_deferred("_open_next_offer")
	else:
		get_tree().paused = false


func _rarity_weight(rarity: String) -> float:
	match rarity:
		"Commun":
			return 55.0
		"Peu commun":
			return 25.0
		"Rare":
			return 13.0
		"Épique":
			return 6.0
		"Légendaire":
			return 1.0

	return 0.0


func _draw_cards() -> Array:
	var pool := all_cards.duplicate()
	var result: Array = []

	while result.size() < 3 and not pool.is_empty():
		var total_weight := 0.0

		for card in pool:
			total_weight += _rarity_weight(card["rarity"])

		var roll := randf() * total_weight
		var accumulated := 0.0

		for i in range(pool.size()):
			accumulated += _rarity_weight(pool[i]["rarity"])

			if roll <= accumulated:
				result.append(pool[i])
				pool.remove_at(i)
				break

	return result
