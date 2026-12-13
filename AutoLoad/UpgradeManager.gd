extends Node

signal choices_ready(cards: Array)

var pending_levels: int = 0
var waiting_for_choice: bool = false
var waiting_for_shockwave: bool = false

var shockwave: Node = null

var all_cards: Array[Dictionary] = [
	{
		"id": "max_hp",
		"name": "Reinforced Heart",
		"rarity": "Common",
		"description": "+30 Max HP",
		"stat": "max_health",
		"amount": 30.0,
		"color": Color("#A5B5C5"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_HP_Health_Heart_Small.png")
	},
	{
		"id": "damage",
		"name": "Overload",
		"rarity": "Rare",
		"description": "+25% Damage",
		"stat": "damage",
		"amount": 0.25,
		"color": Color("#479BFF"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_Strength_Fist_Melee_Attack.png")
	},
	{
		"id": "speed",
		"name": "Overclock",
		"rarity": "Uncommon",
		"description": "+10% Movement Speed",
		"stat": "speed",
		"amount": 0.10,
		"color": Color("#55E58A"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_Dexterity_Agility_Boots_Movement_Speed.png")
	},
	{
		"id": "max_hp_2",
		"name": "Colossal Heart",
		"rarity": "Epic",
		"description": "+60 Max HP",
		"stat": "max_health",
		"amount": 60.0,
		"color": Color("#C66AFF"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_HP_Health_Heart_Small.png")
	},
	{
		"id": "damage_2",
		"name": "Annihilation",
		"rarity": "Legendary",
		"description": "+50% Damage",
		"stat": "damage",
		"amount": 0.50,
		"color": Color("#FFC34D"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_Strength_Fist_Melee_Attack.png")
	},
	{
		"id": "attaque_speed",
		"name": "Rapid Fire",
		"rarity": "Rare",
		"description": "+25% Fire Rate",
		"stat": "fire_rate",
		"amount": 0.25,
		"color": Color("#FF6B6B"),
		"icon": preload("res://Sprites/Icons/RPG_Spell_Skill_Magic_Ice_Hailstorm_Blizzard_Frost.png")
	},
	{
		"id": "xp_boost",
		"name": "XP Reactor",
		"rarity": "Epic",
		"description": "+25% XP Gain",
		"stat": "xp_gain",
		"amount": 0.25,
		"color": Color("#FFD166"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_Intelligence_Intellect_Brain_Wisdom_Thinking_IQ.png")
	},
	{
		"id": "range",
		"name": "Enhanced Targeting",
		"rarity": "Uncommon",
		"description": "+75 Attack Range",
		"stat": "attack_range",
		"amount": 75.0,
		"color": Color("#55D6FF"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_Accuracy_Ranged_Target.png")
	},
	{
		"id": "magnet",
		"name": "Quantum Magnet",
		"rarity": "Rare",
		"description": "+50% Pickup Range",
		"stat": "xp_pickup",
		"amount": 0.50,
		"color": Color("#55E5D5"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_Magnetism.png")
	},
	{
		"id": "double_shot",
		"name": "Double Shot",
		"rarity": "Epic",
		"description": "+1 Simultaneous Projectile",
		"stat": "projectile_count",
		"amount": 1.0,
		"color": Color("#C66AFF"),
		"icon": preload("res://Sprites/Icons/RPG_Skill_Multishot_Arrows_Ranged_Attack.png")
	},
	{
		"id": "triple_shot",
		"name": "Triple Threat",
		"rarity": "Legendary",
		"description": "+2 Simultaneous Projectiles",
		"stat": "projectile_count",
		"amount": 2.0,
		"color": Color("#FFC34D"),
		"icon": preload("res://Sprites/Icons/RPG_Skill_Multishot_Arrows_Ranged_Attack.png")
	},
	{
		"id": "ricochet",
		"name": "Ricochet",
		"rarity": "Epic",
		"description": "+1 Ricochet per Projectile",
		"stat": "ricochet",
		"amount": 1.0,
		"color": Color("#C66AFF"),
		"icon": preload("res://Sprites/Icons/Ricochet.png")
	},
	{
		"id": "pierce",
		"name": "Armor-Piercing Rounds",
		"rarity": "Epic",
		"description": "+1 Pierce per Projectile",
		"stat": "pierce",
		"amount": 1.0,
		"color": Color("#55D6FF"),
		"icon": preload("res://Sprites/Icons/piercing.png")
	},
	{
		"id": "omnivampirism",
		"name": "Omnivampirism",
		"rarity": "Epic",
		"description": "Heal for 3% of damage dealt",
		"stat": "omnivampirism",
		"amount": 0.03,
		"color": Color("#FF647C"),
		"icon": preload("res://Sprites/Icons/RPG_Skill_Teeth_Fangs_Bite_Beast_Vampire_Blood_Leech_Damage.png")
	}
]


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	if not XpManager.level_up.is_connected(_on_level_up):
		XpManager.level_up.connect(_on_level_up)


# ==========================================
# LEVEL UP
# ==========================================

func _on_level_up(_new_level: int) -> void:
	if PlayerStats.dead:
		return

	pending_levels += 1

	if not waiting_for_choice and not waiting_for_shockwave:
		call_deferred("_start_next_level")


# ==========================================
# START LEVEL UP
# ==========================================

func _start_next_level() -> void:
	if waiting_for_choice or waiting_for_shockwave:
		return

	if pending_levels <= 0:
		return

	if PlayerStats.dead:
		pending_levels = 0
		get_tree().paused = false
		return

	pending_levels -= 1
	waiting_for_shockwave = true

	# Pause the game.
	get_tree().paused = true

	# Wait one frame for the scene to be ready.
	await get_tree().process_frame

	# Find the Shockwave.
	shockwave = get_tree().get_first_node_in_group("level_up_effect")

	if is_instance_valid(shockwave):
		pass
		#print("SHOCKWAVE FOUND: ", shockwave.get_path())

		if not shockwave.effect_finished.is_connected(_on_shockwave_finished):
			shockwave.effect_finished.connect(_on_shockwave_finished)

		shockwave.play_shockwave()
	else:
		push_warning("Shockwave not found: displaying cards directly")
		_on_shockwave_finished()


# ==========================================
# SHOCKWAVE FINISHED
# ==========================================

func _on_shockwave_finished() -> void:
	if not waiting_for_shockwave:
		return

	waiting_for_shockwave = false

	if PlayerStats.dead:
		pending_levels = 0
		get_tree().paused = false
		return

	_open_upgrade_choices()


# ==========================================
# DISPLAY UPGRADE CARDS
# ==========================================

func _open_upgrade_choices() -> void:
	if waiting_for_choice:
		return

	if PlayerStats.dead:
		get_tree().paused = false
		return

	waiting_for_choice = true

	var choices: Array = _draw_cards()

	choices_ready.emit(choices)


# ==========================================
# CHOOSE UPGRADE
# ==========================================

func choose_upgrade(card_id: String) -> void:
	if not waiting_for_choice:
		return

	if PlayerStats.dead:
		_cancel_upgrades()
		return

	var selected_card: Dictionary = {}

	for card in all_cards:
		if card["id"] == card_id:
			selected_card = card
			break

	if selected_card.is_empty():
		push_warning("Upgrade not found: " + card_id)
		return

	PlayerStats.apply_upgrade(
		selected_card["stat"],
		float(selected_card["amount"])
	)

	waiting_for_choice = false

	# Is another level-up pending?
	if pending_levels > 0:
		call_deferred("_start_next_level")
	else:
		get_tree().paused = false


# ==========================================
# CANCEL UPGRADES
# ==========================================

func _cancel_upgrades() -> void:
	pending_levels = 0
	waiting_for_choice = false
	waiting_for_shockwave = false

	get_tree().paused = false


# ==========================================
# RARITIES
# ==========================================

func _rarity_weight(rarity: String) -> float:
	match rarity:
		"Common":
			return 55.0

		"Uncommon":
			return 25.0

		"Rare":
			return 13.0

		"Epic":
			return 6.0

		"Legendary":
			return 1.0

	return 0.0


# ==========================================
# DRAW UPGRADE CARDS
# ==========================================

func _draw_cards() -> Array:
	var pool: Array = all_cards.duplicate(true)
	var result: Array = []

	while result.size() < 3 and not pool.is_empty():
		var total_weight: float = 0.0

		for card in pool:
			total_weight += _rarity_weight(card["rarity"])

		if total_weight <= 0.0:
			break

		var roll: float = randf() * total_weight
		var accumulated: float = 0.0

		for i in range(pool.size()):
			accumulated += _rarity_weight(pool[i]["rarity"])

			if roll <= accumulated:
				result.append(pool[i])
				pool.remove_at(i)
				break

	return result
