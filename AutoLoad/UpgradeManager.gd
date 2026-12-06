extends Node

signal choices_ready(cards: Array)

var pending_levels: int = 0
var waiting_for_choice: bool = false

var all_cards: Array[Dictionary] = [
	{
		"id": "max_hp",
		"name": "Cœur renforcé",
		"rarity": "Commun",
		"description": "+30 points de vie maximum",
		"color": Color("#A5B5C5")
	},
	{
		"id": "damage",
		"name": "Surcharge",
		"rarity": "Rare",
		"description": "+25% de dégâts",
		"color": Color("#479BFF")
	},
	{
		"id": "speed",
		"name": "Survoltage",
		"rarity": "Peu commun",
		"description": "+10% de vitesse",
		"color": Color("#55E58A")
	},
	{
		"id": "max_hp_2",
		"name": "Cœur colossal",
		"rarity": "Épique",
		"description": "+60 points de vie maximum",
		"color": Color("#C66AFF")
	},
	{
		"id": "damage_2",
		"name": "Destruction",
		"rarity": "Légendaire",
		"description": "+50% de dégâts",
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

	var player := get_tree().get_first_node_in_group("player")

	if player:
		player.apply_upgrade(card_id)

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
