extends Node3D

@onready var items_cast: RayCast3D = $"../../Head/ItemsCast"
@onready var hand: Node3D = $"../../Head/Hand"

var object: RigidBody3D
var lerp_speed: float = 5.0
var ObjectTaked: bool = false
var previous_position: Vector3 

signal item_picked(ItemID: int)
signal item_dropped()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("TakeObject"):
		var collider = items_cast.get_collider()
		if collider and collider.is_in_group("Grabble") and !ObjectTaked:
			if collider is RigidBody3D:
				object = collider
				ObjectTaked = !ObjectTaked
				emit_signal("item_picked", object.get_meta("ItemID"))
				if ObjectTaked:
					previous_position = object.global_position
			else:
				print("Ошибка: Объект не является RigidBody3D!")
		else:
			if ObjectTaked:
				if object:
					object.freeze = false
					object.collision_layer = 1
					object.collision_mask = 1
				ObjectTaked = false
				emit_signal("item_dropped")
				object = null

func _process(delta: float) -> void:
	if ObjectTaked and object:
		var current_position = object.global_position
		object.global_position = object.global_position.lerp(hand.global_position, delta * lerp_speed)
		var velocity = (object.global_position - previous_position) / delta
		previous_position = object.global_position
		object.freeze = true
	else:
		if object:
			var velocity = (object.global_position - previous_position) / delta
			object.linear_velocity = velocity 
			object.freeze = false
			object.collision_layer = 1 
			object.collision_mask = 1
			object = null
