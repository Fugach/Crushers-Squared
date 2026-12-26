extends Node2D

var ROCKET = GlobalVars.ROCKET

@onready var Sprite : Node2D = $Sprite2D
@onready var Spawnpoint : Marker2D = $Sprite2D/Spawnpoint
@onready var ShootCooldown = $ShootCooldown
@onready var GrabLeft = $Sprite2D/GrabLeft
@onready var GrabRight = $Sprite2D/GrabRight
@onready var Anims: AnimationPlayer = $AnimationPlayer


var can_shoot: bool = true
var current_angle: float = 0.0
var my_owner : Node2D = null
const type : GlobalVars.Weapons = GlobalVars.Weapons.ROCKET_LAUNCHER
const my_cursor = GlobalVars.SPLASH

func _process(_delta: float) -> void:
	logic()

func logic() -> void:
	var angle : int = int(global_rotation_degrees) % 360
	if abs(angle) < 90:
		Sprite.scale.y = 1
	else:
		Sprite.scale.y = -1

func shoot() -> void:
	if not can_shoot:
		return
	else:
		can_shoot = false
	ShootCooldown.start()
	Anims.play("shoot")
	$shoot.pitch_scale = randf_range(0.8, 1.2)
	$shoot.play()
	var new_rocket : Node2D = ROCKET.instantiate()
	new_rocket.global_position = Spawnpoint.global_position
	new_rocket.global_rotation = Spawnpoint.global_rotation
	new_rocket.damage_amount = 10
	new_rocket.my_owner = my_owner
	GlobalVars.main_node.add_child(new_rocket)

func pull_out() -> void:
	can_shoot = false
	Anims.play("pull_out")
func put_away() -> void:
	can_shoot = false
	$ShootCooldown.stop()
	Anims.play("put_away")

func _on_cooldown_timeout() -> void:
	can_shoot = true


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == 'pull_out':
		can_shoot = true
