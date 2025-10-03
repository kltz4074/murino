extends RigidBody3D

var speed = 5.0

func _physics_process(delta):
	var move = Vector3.ZERO
	
	if Input.is_action_pressed("up"):
		move += Vector3(0, 0, -1)
	if Input.is_action_pressed("down"):
		move += Vector3(0, 0, 1)
	if Input.is_action_pressed("left"):
		move += Vector3(-1, 0, 0)
	if Input.is_action_pressed("right"):
		move += Vector3(1, 0, 0)	
	if Input.is_action_pressed("jump"):
		move += Vector3(0, 1, 0)
		
		
		
	# нормализуем вектор
	move = move.normalized() * speed
	
	linear_velocity.x = move.x
	linear_velocity.z = move.z
