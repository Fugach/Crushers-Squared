extends Node2D

var targets : Array[Node2D] = []
var power : float = 500.0
var damage_amount : int = 10

func _ready() -> void:
	$Babax.rotation_degrees = randi_range(0, 360)
	$AnimationPlayer.play("babax")
	$Sound.pitch_scale = randf_range(0.75, 1.25)
	$Sound.play()

func _physics_process(_delta: float) -> void:
	set_physics_process(false)
	$Area2D/CollisionShape2D.disabled = true
	push_targets()

func push_targets() -> void:
	for body in targets:
		var dir : Vector2 = (body.global_position - global_position).normalized()
		if body is CharacterBody2D:
			body = body as CharacterBody2D
			if body.has_method('push'):
				body.push(power, dir)
			else:
				body.velocity += power * dir
		elif body is RigidBody2D:
			body = body as RigidBody2D
			body.apply_impulse(power * dir)

func _on_babax_collision_body_entered(body: Node2D) -> void:
	targets.append(body)


func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	call_deferred('queue_free')
