extends RigidBody2D

var type : GlobalVars.Weapons
@onready var SpawnCooldown : Timer = $SpawnCooldown

const weapons : Dictionary = {
	GlobalVars.Weapons.PISTOL : "uid://cdavqdqek4rr5",
	GlobalVars.Weapons.SHOTGUN : "uid://bsecy8dw60b21",
	GlobalVars.Weapons.ROCKET_LAUNCHER : "uid://brcehntt6lxn6",
	GlobalVars.Weapons.FLAMETHROWER : "uid://dpyw2wrkrp64a",
}
const textures : Dictionary = {
	GlobalVars.Weapons.PISTOL : "Pistol",
	GlobalVars.Weapons.SHOTGUN : "Flamethrower",
	GlobalVars.Weapons.ROCKET_LAUNCHER : "Rocket Launcher",
	GlobalVars.Weapons.FLAMETHROWER : "Flamethrower",
}
@onready var collisions : Dictionary = {
	GlobalVars.Weapons.PISTOL : $Collision_pistol,
	GlobalVars.Weapons.SHOTGUN : $Collision_shotgun,
	GlobalVars.Weapons.ROCKET_LAUNCHER : $Collision_rocket_launcher,
	GlobalVars.Weapons.FLAMETHROWER : $Collision_flamethrower,
}

@onready var Sprite : AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	SpawnCooldown.start()
	for node in get_children():
		if node is CollisionPolygon2D:
			node.disabled = true
	if type in weapons.keys() and\
	   type in textures.keys() and\
	   type in collisions.keys():
		Sprite.animation = textures.get(type)
		collisions.get(type).disabled = false
	else:
		push_error("Unknown weapon: ", type)

func _physics_process(_delta: float) -> void:
	if global_position.y > 5000 and linear_velocity.y > 5000:
		print('bye-bye!')
		queue_free()

func push(pwr : float, dir : Vector2) -> void:
	linear_velocity += dir * pwr

func pick_up(character : Node2D) -> void:
	if not SpawnCooldown.is_stopped():
		return
	set_deferred("freeze", true)
	hide()
	if character == GlobalVars.player:
		for x in GlobalVars.player.inventory:
				if null == GlobalVars.player.inventory[x]:
					var new_weapon : Node2D = load(weapons.get(type)).instantiate()
					new_weapon.my_owner = character
					GlobalVars.player.call_deferred("add_child", new_weapon)
					GlobalVars.player.inventory.set(x, new_weapon)
					GlobalVars.player.call_deferred('switch_to', x)
					queue_free()
					return
