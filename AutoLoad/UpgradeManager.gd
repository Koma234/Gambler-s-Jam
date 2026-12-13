
extends Node

signal choices_ready(cards: Array)

var pending_levels: int = 0
var waiting_for_choice: bool = false
var waiting_for_shockwave: bool = false

var shockwave: Node = null

var all_cards: Array[Dictionary] = [
	{
		"id": "max_hp",
		"name": "Cœur renforcé",
		"rarity": "Commun",
		"description": "+30 PV maximum",
		"stat": "max_health",
		"amount": 30.0,
		"color": Color("#A5B5C5"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_HP_Health_Heart_Small.png")
	},
	{
		"id": "damage",
		"name": "Surcharge",
		"rarity": "Rare",
		"description": "+25% de dégâts",
		"stat": "damage",
		"amount": 0.25,
		"color": Color("#479BFF"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_Strength_Fist_Melee_Attack.png")
	},
	{
		"id": "speed",
		"name": "Survoltage",
		"rarity": "Peu commun",
		"description": "+10% de vitesse",
		"stat": "speed",
		"amount": 0.10,
		"color": Color("#55E58A"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_Dexterity_Agility_Boots_Movement_Speed.png")
	},
	{
		"id": "max_hp_2",
		"name": "Cœur colossal",
		"rarity": "Épique",
		"description": "+60 PV maximum",
		"stat": "max_health",
		"amount": 60.0,
		"color": Color("#C66AFF"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_HP_Health_Heart_Small.png")
	},
	{
		"id": "damage_2",
		"name": "Destruction",
		"rarity": "Légendaire",
		"description": "+50% de dégâts",
		"stat": "damage",
		"amount": 0.50,
		"color": Color("#FFC34D"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_Strength_Fist_Melee_Attack.png")
	},
	{
		"id": "attaque_speed",
		"name": "Surcadence",
		"rarity": "Rare",
		"description": "+25% de cadence de tir",
		"stat": "fire_rate",
		"amount": 0.25,
		"color": Color("#FF6B6B"),
		"icon": preload("res://Sprites/Icons/RPG_Spell_Skill_Magic_Ice_Hailstorm_Blizzard_Frost.png")
	},
	{
		"id": "xp_boost",
		"name": "Réacteur d'expérience",
		"rarity": "Épique",
		"description": "+25% d'XP gagnée",
		"stat": "xp_gain",
		"amount": 0.25,
		"color": Color("#FFD166"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_Intelligence_Intellect_Brain_Wisdom_Thinking_IQ.png")
	},
	{
		"id": "range",
		"name": "Visée améliorée",
		"rarity": "Peu commun",
		"description": "+75 de portée",
		"stat": "attack_range",
		"amount": 75.0,
		"color": Color("#55D6FF"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_Accuracy_Ranged_Target.png")
	},
	{
		"id": "magnet",
		"name": "Aimant quantique",
		"rarity": "Rare",
		"description": "+50% de portée de collecte",
		"stat": "xp_pickup",
		"amount": 0.50,
		"color": Color("#55E5D5"),
		"icon": preload("res://Sprites/Icons/RPG_Stat_Magnetism.png")
	},
	{
		"id": "double_shot",
		"name": "Double tir",
		"rarity": "Épique",
		"description": "+1 projectile simultané",
		"stat": "projectile_count",
		"amount": 1.0,
		"color": Color("#C66AFF"),
		"icon": preload("res://Sprites/Icons/RPG_Skill_Multishot_Arrows_Ranged_Attack.png")
	},
	{
		"id": "triple_shot",
		"name": "Triple menace",
		"rarity": "Légendaire",
		"description": "+2 projectiles simultanés",
		"stat": "projectile_count",
		"amount": 2.0,
		"color": Color("#FFC34D"),
		"icon": preload("res://Sprites/Icons/RPG_Skill_Multishot_Arrows_Ranged_Attack.png")
	},
	{
		"id": "ricochet",
		"name": "Balle rebondissante",
		"rarity": "Épique",
		"description": "+1 ricochet par projectile",
		"stat": "ricochet",
		"amount": 1.0,
		"color": Color("#C66AFF"),
		"icon": preload("res://Sprites/Icons/Ricochet.png")
		},
		{
		"id": "pierce",
		"name": "Munitions perforantes",
		"rarity": "Épique",
		"description": "+1 transpercement par projectile",
		"stat": "pierce",
		"amount": 1.0,
		"color": Color("#55D6FF"),
		"icon": preload("res://Sprites/Icons/piercing.png")
		},
	{
		"id": "omnivampirism",
		"name": "Omnivampirisme",
		"rarity": "Épique",
		"description": "Récupère 3% des dégâts infligés en PV",
		"stat": "omnivampirism",
		"amount": 0.03,
		"color": Color("#FF647C"),
		"icon": preload("res://Sprites/Icons/RPG_Skill_Teeth_Fangs_Bite_Beast_Vampire_Blood_Leech_Damage.png")
	}
]


# ==========================================
# INITIALISATION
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
# DÉMARRAGE DU LEVEL UP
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

	# Mettre le jeu en pause.
	get_tree().paused = true

	# Laisser une frame pour que la scène soit disponible.
	await get_tree().process_frame

	# Récupérer la Shockwave.
	shockwave = get_tree().get_first_node_in_group("level_up_effect")

	if is_instance_valid(shockwave):
		pass
		#print("SHOCKWAVE TROUVÉE : ", shockwave.get_path())

		if not shockwave.effect_finished.is_connected(_on_shockwave_finished):
			shockwave.effect_finished.connect(_on_shockwave_finished)

		shockwave.play_shockwave()
	else:
		push_warning("Shockwave introuvable : affichage direct des cartes")
		_on_shockwave_finished()


# ==========================================
# FIN DE LA SHOCKWAVE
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
# AFFICHAGE DES CARTES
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
# CHOIX D'AMÉLIORATION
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
		push_warning("Amélioration introuvable : " + card_id)
		return

	PlayerStats.apply_upgrade(
		selected_card["stat"],
		float(selected_card["amount"])
	)

	waiting_for_choice = false

	# Un autre niveau attend ?
	if pending_levels > 0:
		call_deferred("_start_next_level")
	else:
		get_tree().paused = false

# ==========================================
# ANNULATION
# ==========================================

func _cancel_upgrades() -> void:
	pending_levels = 0
	waiting_for_choice = false
	waiting_for_shockwave = false

	get_tree().paused = false

# ==========================================
# RARETÉS
# ==========================================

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


# ==========================================
# TIRAGE DES CARTES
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
