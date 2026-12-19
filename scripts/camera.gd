class_name MouseCamera extends Camera3D

const MIN_PITCH: float = deg_to_rad(-89.9)
const MAX_PITCH: float = deg_to_rad(+89.9)

@export var sens: float = 0.005
@export var targetRotateH: Node3D
@export var targetRotateV: Node3D

var pitch: float = 0.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		targetRotateH.rotate_y(-event.relative.x * sens)
		
		pitch = clamp(
			pitch - event.relative.y * sens,
			MIN_PITCH,
			MAX_PITCH,
		)
		
		targetRotateV.rotation.x = pitch
	
