class_name PlayerCharacter extends CharacterBody3D

@export var accel: float
@export var topSpeed: float
@export var jump: float
@export var gravity: float
@export var drag: float
@export var airDrag: float
@export var wjSpeed: Vector2
@export var wjUppies: float
@export_group("Sliding")
@export var slideThreshold: float
@export var maxSlideCooldown: float
@export var slideImpulse: float
@export var slideDuration: float
@export var slideDrag: float
@export var standHeight: float
@export var slideHeight: float
@export var slideHead: float
@export var standHead: float
@export var topSlopeSpeed: float

var slideCooldown: float
var sliding: bool
var slideDir: Vector2
var slideID: int = -1
var onSlope: bool

func _physics_process(Δ: float) -> void:
	var onFloor: bool = is_on_floor()
	
	var targetHeight: float = slideHeight if ( sliding ) else standHeight
	($"CollisionShape3D".shape as CapsuleShape3D).height = lerpf(
		($"CollisionShape3D".shape as CapsuleShape3D).height, targetHeight, 15.0 * Δ
	)
	$"CollisionShape3D".position.y = ($"CollisionShape3D".shape as CapsuleShape3D).height * 0.5
	var targetHeadHeight: float = slideHead if ( sliding ) else standHead
	$"Head".position.y = lerpf(
		$"Head".position.y, targetHeadHeight, 15.0 * Δ
	)
	
	slideCooldown -= Δ
	
	if not onFloor:
		velocity += gravity * get_gravity() * Δ
		
		if sliding:
			_onSlideFinished(slideID)
			
	var inputDir: Vector2 = Input.get_vector("a", "d", "w", "s")
	var direction: Vector3 = (transform.basis * Vector3(inputDir.x, 0, inputDir.y)).normalized()
	
	if onFloor:
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump
			_onSlideFinished(slideID)
		
		var hVelocity: float = Vector2(velocity.x, velocity.z).length()
		
		if (
			Input.is_action_just_pressed("slide") and
			hVelocity > slideThreshold and
			slideCooldown <= 0.0
		):
			# Setup
			slideCooldown = maxSlideCooldown
			sliding = true
			var facing := Vector2(direction.x, direction.z).normalized()
			#var moving := Vector2(velocity.x, velocity.z).normalized()
			#slideDir = moving.lerp(facing, remap(moving.dot(facing), -1.0, 1.0, 1.0, 0.0)) # Weird but fun # I lied
			slideDir = facing
			slideID = randi()
			
			# Initial impulse
			var impulse: Vector2 = slideImpulse * slideDir
			velocity += Vector3(impulse.x, 0.0, impulse.y)
			
			get_tree().create_timer(slideDuration).timeout.connect(_onSlideFinished.bind(slideID))
	
	# Main movement!!
	if Input.is_action_just_released("slide"):
			_onSlideFinished(slideID)
	
	if sliding:
		var floorNormal: Vector3 = get_floor_normal()
		var floorNormalXZ := Vector2(floorNormal.x, floorNormal.z).normalized()
		var slippyBlippy: Vector2 = floorNormalXZ * topSlopeSpeed
		onSlope = slideDir.dot(floorNormalXZ) > 0.0
		velocity = velocity.move_toward(
			(
				Vector3(slippyBlippy.x, -15.0, slippyBlippy.y) # here
				if ( onSlope ) else
				Vector3(0.0, velocity.y, 0.0)
			),
			slideDrag * Δ
		)
	else:
		var targetVel: Vector3 = direction * topSpeed;
		var usedDrag: float = (drag if ( is_on_floor() ) else airDrag)
		var delta: float = (accel if ( direction != Vector3.ZERO ) else usedDrag) * Δ
	
		velocity.x = move_toward(velocity.x, targetVel.x, delta)
		velocity.z = move_toward(velocity.z, targetVel.z, delta)
		
		if is_on_wall():
			if Input.is_action_just_pressed("jump"):
				var normal: Vector3 = get_wall_normal()
				velocity += Vector3(wjSpeed.x, wjSpeed.y, wjSpeed.x) * normal + Vector3.UP * wjUppies
				velocity.y = abs(velocity.y)
	
	move_and_slide()

func _onSlideFinished(id: int) -> void:
	if ( id != slideID ): return
	
	while onSlope:
		await get_tree().physics_frame
		if not onSlope: break
	
	sliding = false
