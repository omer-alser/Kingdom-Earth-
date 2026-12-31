extends CharacterBody3D

@export var move_speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var touch_sensitivity: float = 0.004
@export var look_limit_degrees: float = 82.0

@onready var head: Node3D = $Head

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var mobile_input: Vector2 = Vector2.ZERO
var jump_requested: bool = false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_view(relative_motion: Vector2, sensitivity: float) -> void:
	rotate_y(-relative_motion.x * sensitivity)
	head.rotate_x(-relative_motion.y * sensitivity)
	head.rotation.x = clampf(
		head.rotation.x,
		deg_to_rad(-look_limit_degrees),
		deg_to_rad(look_limit_degrees)
	)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_rotate_view(event.relative, mouse_sensitivity)
	elif event is InputEventScreenDrag:
		var screen_width := get_viewport().get_visible_rect().size.x
		if event.position.x > screen_width * 0.42:
			_rotate_view(event.relative, touch_sensitivity)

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
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()

	if direction.length_squared() > 0.001:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 2.5)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 2.5)

	move_and_slide()
