class_name MouseCamera extends Camera3D

const MIN_PITCH: float = deg_to_rad(-89.9)
const MAX_PITCH: float = deg_to_rad(+89.9)

@export var sens: float = 0.005
@export var targetRotateH: Node3D
@export var targetRotateV: Node3D
@export var zoomFOV: float
@export_range(0.0, 1.0) var zoomSensFract: float

var pitch: float = 0.0
var usedSens: float = sens

@onready var normalFOV: float = fov

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		targetRotateH.rotate_y(-(event as InputEventMouseMotion).relative.x * usedSens) # I love typing
		
		pitch = clampf(
			pitch - (event as InputEventMouseMotion).relative.y * usedSens, # I love typing 2 electric boogaloo
			MIN_PITCH,
			MAX_PITCH,
		)
		
		targetRotateV.rotation.x = pitch
	
func _process(Δ: float) -> void:
	var zoomed: bool = Input.is_action_pressed("zoom")
	fov = lerpf(fov, (zoomFOV if ( zoomed ) else normalFOV), 15.0 * Δ)
	usedSens = (zoomSensFract * sens) if ( zoomed ) else sens
