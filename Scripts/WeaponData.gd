
extends Resource
class_name WeaponData

@export_category("Identité")
@export var weapon_name: String = "New Weapon"

@export_category("Scène")
@export var weapon_scene: PackedScene

@export_category("Textures")
@export var front_hand_texture: Texture2D
@export var back_hand_texture: Texture2D

@export_category("Positions")
@export var front_hand_offset: Vector2
@export var back_hand_offset: Vector2
@export var weapon_offset: Vector2

@export_category("Affichage")
@export var weapon_z_index: int = 1
