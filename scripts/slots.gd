extends Control

@onready var box_container: BoxContainer = $BoxContainer
@onready var ui_slots : Array[TextureButton] = [$"BoxContainer/0"]
@onready var selector: Sprite2D = $Current

const EMPTY = preload("uid://d0lihokvpkx2s")
const PISTOL = preload("uid://cchgved8conpv")
const ROCKET_LAUNCHER = preload("uid://cdah5x13dmpmc")
const SHOTGUN = preload("uid://3hj22n845p05")
const UNKNOWN = preload("uid://b1uji6gi8lyat")
var textures : Dictionary = {
	GlobalVars.Weapons.NOTHING: EMPTY,
	GlobalVars.Weapons.PISTOL: PISTOL,
	GlobalVars.Weapons.ROCKET_LAUNCHER: ROCKET_LAUNCHER,
	GlobalVars.Weapons.SHOTGUN: SHOTGUN,
}

var current : int = 0

func _ready() -> void:
	selector.global_position = ui_slots.get(current).global_position


func _process(_delta: float) -> void:
	selector.global_position = lerp(
		selector.global_position,
		ui_slots.get(current).global_position,
		0.5
	)

func add_slot() -> void:
	if len(ui_slots) > 8:
		return
	var new_slot : TextureButton = TextureButton.new()
	new_slot.texture_normal = EMPTY
	new_slot.pressed.connect(func select() -> void: current = len(ui_slots))
	new_slot.name = str(len(ui_slots))
	box_container.add_child(new_slot)
	ui_slots.append(new_slot)
	if len(GlobalVars.player.inventory) != len(ui_slots):
		GlobalVars.player.inventory[len(GlobalVars.player.inventory)] = null
	update()


func check() -> void:
	if len(ui_slots) < len(GlobalVars.player.inventory):
		print('Adding more ', len(GlobalVars.player.inventory) - len(ui_slots), ' slots to HUD')
		for i in range(len(GlobalVars.player.inventory) - len(ui_slots)):
			add_slot()

func update() -> void:
	if GlobalVars.player == null:
		push_error('no player no slots')
	for i in range(len(ui_slots)):
		var slot : TextureButton = ui_slots[i]
		var weapon : Node2D = GlobalVars.player.inventory.get(i)
		if weapon == null:
			slot.texture_normal = EMPTY
		else:
			var tex : CompressedTexture2D = textures.get(weapon.type)
			if tex == null:
				tex = UNKNOWN
			slot.texture_normal = tex
