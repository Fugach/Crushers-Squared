extends Control

@onready var Camera : Camera2D = $"../../../Camera"
@onready var label : Label = $HP/Label
@onready var Bar : TextureProgressBar = $HP/HPBar
@onready var Bar_sm : TextureProgressBar  = $HP/HPBar_smooth
@onready var Delay : Timer = $HP/Delay
@onready var ammo: Control = $Ammo
@onready var bag: Sprite2D = $Ammo/Bag
@onready var anims: AnimationPlayer = $"../AnimationPlayer"
@onready var shake_timer: Timer = $ShakeTimer

var bags : Dictionary = {
	GlobalVars.Weapons.PISTOL : preload("uid://m307ys63pn32"),
	GlobalVars.Weapons.ROCKET_LAUNCHER : preload("uid://dgl040e6ak0oh"),
	GlobalVars.Weapons.SHOTGUN : preload("uid://bllb3yhae4q0t"),
}
var last_anim : String = 'RESET'
var is_shaking : bool = false
var shake_power : float = 0.0
var edinki_streak : int = 0

func _process(delta: float) -> void:
	if is_shaking:
		bag.position += Vector2(randf_range(shake_power * -1, shake_power), randf_range(shake_power * -1, shake_power))
	else:
		bag.position = lerp(bag.position, Vector2(-45, -44), 0.5)
	scale = Camera.scale
	update_hpbar()

func update_hpbar() -> void:
	var hp : int = GlobalVars.player.stats['HP']
	label.text = str(hp)
	if Bar.value != float(hp):
		Bar.value = lerp(Bar.value, float(hp), 0.5)

func shake(time : float, power : float) -> void:
	is_shaking = true
	shake_power = power 
	shake_timer.start(time)

func update(stats : Dictionary) -> void:
	for thing in stats:
		match thing:
			'MONEY':
				$Fantiki/DisplayTimer.start()
				$Fantiki/Sprite2D/Label.text = 'X' + str(int(GlobalVars.player.stats['MONEY']))
				if last_anim == 'hide_money' or last_anim == 'RESET':
					anims.play("show_money")
					$Fantiki/Sprite2D/first.play()
				elif last_anim == 'show_money' or last_anim == 'shake_money':
					anims.stop()
					anims.play("shake_money")
					edinki_streak += 1
					$Fantiki/Sprite2D/first.stop()
					$Fantiki/Sprite2D/more.pitch_scale = 1.0 + edinki_streak * 0.05
					$Fantiki/Sprite2D/more.play()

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


func _on_display_timer_timeout() -> void:
	anims.play("hide_money")
	edinki_streak = 0


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	last_anim = anim_name
