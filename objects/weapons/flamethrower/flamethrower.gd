extends Node2D

@onready var GrabLeft: Marker2D = $Sprite2D/GrabLeft
@onready var GrabRight: Marker2D = $Sprite2D/GrabRight


const my_cursor = GlobalVars.SPLASH
var my_owner : Node2D = null
const type : GlobalVars.Weapons = GlobalVars.Weapons.FLAMETHROWER
var my_slot : int
var temperature : float = 25
var can_shoot : bool = false

func _ready() -> void:
	pass # Replace with function body.

func _process(delta: float) -> void:
	pass

func shoot():
	if $ShootDelay.time_left > 0 or $OverheatCooldown.time_left > 0 or not can_shoot:
		return
	for i in range(1):
		var flame = GlobalVars.FLAME.instantiate()
		flame.my_owner = my_owner
		flame.global_position = $Sprite2D/ShootPosition.global_position + Vector2.RIGHT.rotated(global_rotation) * (i - 1)
		flame.global_rotation = global_rotation + randf_range(-0.075, 0.075)
		GlobalVars.main_node.add_child(flame)
	$ShootDelay.start()
	#temperature += 25
	if temperature >= 5000:
		$OverheatCooldown.start()

func pull_out():
	$DrawTime.start()
	$AnimationPlayer.play("pull_out")
	show()
	set_process(true)

func put_away():
	can_shoot = false
	hide()
	set_process(false)


func _on_draw_time_timeout() -> void:
	can_shoot = true
func _on_shoot_delay_timeout() -> void:
	can_shoot = true


func _on_overheat_cooldown_timeout() -> void:
	temperature = 25
