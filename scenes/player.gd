extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

var camera_facing := Vector2(0, 0)
@export_range(0.0, 0.5) var sensitivity: float = 0.005
@onready var camera: Camera3D = $Camera3D

enum PlayerState { WALKING, JUMPING, CROUCHING, SLIDING, WALLSLIDING, CLIMBING }
var state := PlayerState.WALKING

# Walking
#@export var coyote_frames: int = 10
#var coyote_timer: int = 0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	
	do_movement(delta, false, state)

	move_and_slide()

## Handles the player movement
## Will use `handle_transition` and recurse on state change
func do_movement(delta: float, _just_changed_state: bool, _old_state: PlayerState) -> void:
	match state:
		PlayerState.WALKING:
			# Add the gravity.
			if not is_on_floor():
				if is_on_wall():
					# TODO: The proper wallsliding vs climbing thing
					return handle_transition(delta, PlayerState.WALLSLIDING)
				else:
					return handle_transition(delta, PlayerState.JUMPING)

			# Handle jump.
			if Input.is_action_just_pressed("Jump"):
				velocity.y = JUMP_VELOCITY

			normal_horizontal_movement(delta)

		# Actually both jumping or falling
		PlayerState.JUMPING:
			if is_on_floor():
				handle_transition(delta, PlayerState.WALKING)
			normal_horizontal_movement(delta)
			velocity += get_gravity() * delta


## Recurses back to `do_movement`
## Will later handle all the animation stuff probably
func handle_transition(delta: float, new_state: PlayerState) -> void:
	var old_state = state
	state = new_state
	do_movement(delta, true, old_state)

func normal_horizontal_movement(_delta: float) -> void:
	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector("Left", "Right", "Forward", "Backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		camera_facing -= event.screen_relative * sensitivity
		camera_facing.y = clampf(camera_facing.y, -TAU/4, TAU/4)
		camera_facing.x = fposmod(camera_facing.x, TAU)
		rotation.y = camera_facing.x
		camera.rotation.x = camera_facing.y
