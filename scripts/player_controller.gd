extends CharacterBody3D

@export var move_speed: float = 6.0
@export var acceleration: float = 18.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var touch_sensitivity: float = 0.004
@export var look_limit_degrees: float = 48.0
@export var turn_speed: float = 10.0

@onready var camera_pivot: Node3D = $CameraPivot

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var mobile_input: Vector2 = Vector2.ZERO
var jump_requested: bool = false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_camera(relative_motion: Vector2, sensitivity: float) -> void:
	camera_pivot.rotate_y(-relative_motion.x * sensitivity)
	camera_pivot.rotate_x(-relative_motion.y * sensitivity)
	camera_pivot.rotation.x = clampf(
		camera_pivot.rotation.x,
		deg_to_rad(-look_limit_degrees),
		deg_to_rad(look_limit_degrees)
	)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative, mouse_sensitivity)
	elif event is InputEventScreenDrag:
		var screen_width := get_viewport().get_visible_rect().size.x
		if event.position.x > screen_width * 0.42:
			_rotate_camera(event.relative, touch_sensitivity)
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if (jump_requested or Input.is_key_pressed(KEY_SPACE)) and is_on_floor():
		velocity.y = jump_velocity
	jump_requested = false

	var keyboard_input := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)
	var input_vector := (keyboard_input + mobile_input).limit_length(1.0)

	var camera_basis := camera_pivot.global_transform.basis
	var forward := -camera_basis.z
	var right := camera_basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()

	var direction := (right * input_vector.x - forward * input_vector.y).normalized()

	if direction.length_squared() > 0.001:
		var target_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * delta)
		velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

	move_and_slide()
