
extends Control

@export var card_scene: PackedScene

@onready var cards_container: HBoxContainer = \
	$Panel/VBoxContainer/CardsContainer

var selection_locked := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

	UpgradeManager.choices_ready.connect(_on_choices_ready)


func _on_choices_ready(cards: Array) -> void:
	selection_locked = false

	for child in cards_container.get_children():
		child.queue_free()

	show()

	for card_data in cards:
		var card = card_scene.instantiate()
		cards_container.add_child(card)

		card.set_data(card_data)
		card.selected.connect(_on_card_selected)


func _on_card_selected(card_id: String) -> void:
	if selection_locked:
		return

	selection_locked = true

	for card in cards_container.get_children():
		if card.card_data.get("id", "") == card_id:
			card.play_selected()
		else:
			card.play_rejected()

	# Laisser le temps de voir la carte sélectionnée
	await get_tree().create_timer(0.75).timeout

	UpgradeManager.choose_upgrade(card_id)
	hide()
