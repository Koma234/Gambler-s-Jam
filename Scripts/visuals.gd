
extends Node2D
class_name PlayerVisuals

@onready var body: Sprite2D = $Body
@onready var back_hand: Sprite2D = $BackHand
@onready var front_hand: Sprite2D = $FrontHand
@onready var weapon_mount: Node2D = $WeaponMount

var facing_right: bool = true

var equipped_weapon: WeaponData
var weapon_instance: Node2D

# Positions originales
var original_front_position: Vector2
var original_back_position: Vector2
var original_weapon_position: Vector2

# Textures originales
var original_front_texture: Texture2D
var original_back_texture: Texture2D

var front_grip: Marker2D
var back_grip: Marker2D


func _ready() -> void:

	original_front_position = front_hand.position
	original_back_position = back_hand.position
	original_weapon_position = weapon_mount.position

	original_front_texture = front_hand.texture
	original_back_texture = back_hand.texture

	process_priority = 10


func _process(_delta: float) -> void:
	update_hand_positions()


func _physics_process(_delta: float) -> void:
	update_hand_positions()


# -------------------------
# ORIENTATION
# -------------------------

func set_facing(direction: Vector2) -> void:

	if absf(direction.x) < 0.01:
		return

	facing_right = direction.x > 0.0

	body.flip_h = not facing_right
	front_hand.flip_h = not facing_right
	back_hand.flip_h = not facing_right

	front_hand.position.x = absf(front_hand.position.x) * (
		1.0 if facing_right else -1.0
	)

	back_hand.position.x = absf(back_hand.position.x) * (
		1.0 if facing_right else -1.0
	)

	weapon_mount.position.x = absf(weapon_mount.position.x) * (
		1.0 if facing_right else -1.0
	)


# -------------------------
# ÉQUIPEMENT
# -------------------------

func equip_weapon(data: WeaponData) -> void:

	if data == null or data.weapon_scene == null:
		return

	unequip_weapon()

	equipped_weapon = data

	front_hand.texture = (
		data.front_hand_texture
		if data.front_hand_texture != null
		else original_front_texture
	)

	back_hand.texture = (
		data.back_hand_texture
		if data.back_hand_texture != null
		else original_back_texture
	)

	front_hand.position = data.front_hand_offset
	back_hand.position = data.back_hand_offset

	weapon_mount.position = data.weapon_offset

	weapon_instance = data.weapon_scene.instantiate() as Node2D

	if weapon_instance == null:
		push_error("La scène de l'arme doit avoir un Node2D comme racine.")
		return

	weapon_mount.add_child(weapon_instance)

	weapon_instance.position = Vector2.ZERO
	weapon_instance.z_index = data.weapon_z_index

	# Appliquer immédiatement l'orientation actuelle
	set_facing(Vector2.RIGHT if facing_right else Vector2.LEFT)


# -------------------------
# DÉSÉQUIPEMENT
# -------------------------

func unequip_weapon() -> void:

	if is_instance_valid(weapon_instance):
		weapon_mount.remove_child(weapon_instance)
		weapon_instance.queue_free()

	weapon_instance = null
	equipped_weapon = null

	front_hand.texture = original_front_texture
	back_hand.texture = original_back_texture

	front_hand.position = original_front_position
	back_hand.position = original_back_position

	weapon_mount.position = original_weapon_position


func update_hand_positions() -> void:

	if not is_instance_valid(weapon_instance):
		return

	front_grip = weapon_instance.get_node_or_null(
        "FrontGrip"
	) as Marker2D

	back_grip = weapon_instance.get_node_or_null(
        "BackGrip"
	) as Marker2D

	if is_instance_valid(front_grip):
		front_hand.global_position = front_grip.global_position
		front_hand.global_rotation = front_grip.global_rotation

	if is_instance_valid(back_grip):
		back_hand.global_position = back_grip.global_position
		back_hand.global_rotation = back_grip.global_rotation
