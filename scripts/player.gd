class_name PlayerCharacter extends CharacterBody3D

@export var accel: float
@export var topSpeed: float
@export var jump: float
@export var gravity: float
@export var drag: float
@export var airDrag: float
@export var slideThreshold: float
@export var maxSlideCooldown: float
@export var slideImpulse: float

var slideCooldown: float
var sliding: bool
var slideDir: Vector2

func _physics_process(Δ: float) -> void:
	var onFloor: bool = is_on_floor()
	
	slideCooldown -= Δ
	
	if not onFloor:
		velocity += gravity * get_gravity() * Δ

	var inputDir: Vector2 = Input.get_vector("a", "d", "w", "s")
	var direction: Vector3 = (transform.basis * Vector3(inputDir.x, 0, inputDir.y)).normalized()
	
	if onFloor:
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump
		
		var hVelocity: float = abs(velocity.x + velocity.z)
		
		if (
			Input.is_action_just_pressed("slide") and
			hVelocity > slideThreshold and
			slideCooldown <= 0.0
		):
			# Setup
			slideCooldown = maxSlideCooldown
			sliding = true
			var facing := Vector2(direction.x, direction.z).normalized()
			var moving := Vector2(velocity.x, velocity.z).normalized()
			slideDir = moving.lerp(facing, remap(moving.dot(facing), -1.0, 1.0, 1.0, 0.0)) # Weird but fun
			
			# Initial impulse
			var impulse: Vector2 = slideImpulse * slideDir
			velocity += Vector3(impulse.x, 0.0, impulse.y)

	var targetVel: Vector3 = direction * topSpeed;
	var usedDrag: float = (drag if ( is_on_floor() ) else airDrag)
	var delta: float = (accel if ( direction != Vector3.ZERO ) else usedDrag) * Δ
	
	velocity.x = move_toward(velocity.x, targetVel.x, delta)
	velocity.z = move_toward(velocity.z, targetVel.z, delta)
	
	move_and_slide()
