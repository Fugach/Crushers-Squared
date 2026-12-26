extends Node2D

@onready var sprite: AnimatedSprite2D = $Sprite2D
var is_player_nearby : bool = false
var is_hovered : bool = false

func _ready() -> void:
	$CanvasLayer.hide()

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed('esc'):
		$CanvasLayer/AnimationPlayer.play("hide")

func _on_texture_button_mouse_entered() -> void:
	is_hovered = true
	if is_player_nearby:
		sprite.play("outline")

func _on_texture_button_mouse_exited() -> void:
	is_hovered = false
	sprite.play("default")


func _on_texture_button_pressed() -> void:
	if is_player_nearby and is_hovered:
		$TextureButton/AudioStreamPlayer2D.play()
		$CanvasLayer.show()
		$CanvasLayer/Control3/Control2/Edinki/Label.text = 'X' + str(int(GlobalVars.player.stats['MONEY']))
		$CanvasLayer/AnimationPlayer.play("show")


func _on_close_pressed() -> void:
	$CanvasLayer/AnimationPlayer.play("hide")


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == 'hide':
		$CanvasLayer.hide()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == GlobalVars.player:
		is_player_nearby = true
		if is_hovered:
			sprite.play("outline")


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == GlobalVars.player:
		is_player_nearby = false
		sprite.play("default")
