
extends CanvasLayer

var is_restarting: bool = false


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS


# =====================================
# MENU PRINCIPAL
# =====================================

func _on_main_menu_pressed() -> void:
	if is_restarting:
		return

	is_restarting = true

	# Restaurer le temps normal.
	get_tree().paused = false
	Engine.time_scale = 1.0
	
	PlayerStats.reset_stats()
	XpManager.reset_run()
	CrankManager.stop_run()
	CrankManager.reset_run()

	get_tree().change_scene_to_file(
		"res://Scènes/main_menu.tscn"
	)


# =====================================
# RECOMMENCER
# =====================================

func _on_retry_pressed() -> void:
	if is_restarting:
		return

	is_restarting = true

	# Restaurer le temps normal.
	Engine.time_scale = 1.0

	# Débloquer le jeu.
	get_tree().paused = false

	# Réinitialiser toutes les statistiques.
	PlayerStats.reset_stats()

	# Réinitialiser l'expérience.
	XpManager.reset_run()

	# Réinitialiser le Crank.
	CrankManager.reset_run()

	# Recharger la scène.
	get_tree().reload_current_scene()
