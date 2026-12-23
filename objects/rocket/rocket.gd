extends Sprite2D

@onready var RayCast: RayCast2D = $RayCast2D

var damage_amount : int = 10
var SPEED: float = 500.0
var my_owner : Node2D

func _physics_process(delta: float) -> void:
	RayCast.force_raycast_update()
	if RayCast.is_colliding() and RayCast.get_collider() != my_owner:
		var babax : Node2D = GlobalVars.ROCKET_EXPLOSION.instantiate()
		babax.global_position = RayCast.get_collision_point()
		babax.damage_amount = damage_amount
		get_parent().add_child(babax)
		queue_free()
	else:
		global_position += Vector2(1, 0).rotated(rotation) * SPEED * delta


func _on_distance_timeout() -> void:
	queue_free()
