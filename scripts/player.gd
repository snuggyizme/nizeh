class_name PlayerCharacter extends CharacterBody3D

@export var accel: float
@export var topSpeed: float
@export var jump: float
@export var gravity: float
@export var drag: float
@export var airDrag: float

func _physics_process(Δ: float) -> void:
	if not is_on_floor():
		velocity += gravity * get_gravity() * Δ

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump

	var inputDir: Vector2 = Input.get_vector("a", "d", "w", "s")
	var direction: Vector3 = (transform.basis * Vector3(inputDir.x, 0, inputDir.y)).normalized()
	
	var targetVel: Vector3 = direction * topSpeed;
	var usedDrag: float = (drag if ( is_on_floor() ) else airDrag)
	var delta: float = (accel if ( direction != Vector3.ZERO ) else usedDrag) * Δ
	
	velocity.x = move_toward(velocity.x, targetVel.x, delta)
	velocity.z = move_toward(velocity.z, targetVel.z, delta)
	
	move_and_slide()
