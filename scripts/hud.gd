extends Control

@onready var Camera : Camera2D = $"../../../Camera"
@onready var label : Label = $HP/Label
@onready var Bar : TextureProgressBar = $HP/HPBar
@onready var Bar_sm : TextureProgressBar  = $HP/HPBar_smooth
@onready var Delay : Timer = $HP/Delay
@onready var ammo: Control = $Ammo
@onready var bag: AnimatedSprite2D = $Ammo/Bag

@onready var shake_timer: Timer = $ShakeTimer


var is_shaking : bool = false
var shake_power : float = 0.0

func _process(delta: float) -> void:
	if is_shaking:
		bag.position += Vector2(randf_range(shake_power * -1, shake_power), randf_range(shake_power * -1, shake_power))
	else:
		bag.position = lerp(bag.position, Vector2(-45, -15), 0.5)
	scale = Camera.scale
	update_hpbar()

func update_hpbar() -> void:
	var hp = GlobalVars.player.stats['HP']
	label.text = str(hp)
	if Bar.value != float(hp):
		Bar.value = lerp(Bar.value, float(hp), 0.5)

func shake(time, power) -> void:
	is_shaking = true
	shake_power = power 
	shake_timer.start(time)

func update(stats : Dictionary) -> void:
	for thing in stats:
		match thing:
			'MONEY':
				$Fantiki/Label.text = 'X ' + str(GlobalVars.player.stats['MONEY'])

func _on_timer_timeout() -> void:
	while not (Bar_sm.value - 1 == Bar.value) and not (Bar_sm.value == Bar.value):
		Bar_sm.value = lerp(Bar_sm.value, Bar.value, 0.5)
		await get_tree().process_frame

func _on_upgrade_1_mouse_entered() -> void:
	if not $Table/Upgrade1.disabled:
		$Table/Upgrade1/choose.play()
func _on_upgrade_2_mouse_entered() -> void:
	if not $Table/Upgrade1.disabled:
		$Table/Upgrade2/choose.play()
func _on_upgrade_3_mouse_entered() -> void:
	if not $Table/Upgrade1.disabled:
		$Table/Upgrade3/choose.play()


func _on_hp_bar_value_changed(value: float) -> void:
	Delay.start()
	if value <= 0:
		value = 0
		label.text = "0"
		GlobalVars.player.stats['HP'] = 0
		get_parent().get_parent().death()


func _on_shake_timer_timeout() -> void:
	is_shaking = false
