extends Node3D

@onready var player: CharacterBody3D = $Player

var held_directions: Dictionary = {}

func _ready() -> void:
	_build_world()
	_build_mobile_hud()

func _material(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _box(parent: Node3D, label: String, position: Vector3, size: Vector3, material: Material, solid: bool = true) -> Node3D:
	var body: Node3D
	if solid:
		body = StaticBody3D.new()
	else:
		body = Node3D.new()
	body.name = label
	body.position = position
	parent.add_child(body)

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	mesh_instance.mesh = mesh
	body.add_child(mesh_instance)

	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
	return body

func _cylinder(parent: Node3D, label: String, position: Vector3, radius: float, height: float, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.material = material
	mesh_instance.mesh = mesh
	mesh_instance.position = position
	parent.add_child(mesh_instance)

func _build_world() -> void:
	var grass := _material(Color(0.19, 0.34, 0.18))
	var asphalt := _material(Color(0.075, 0.085, 0.10))
	var concrete := _material(Color(0.48, 0.49, 0.46))
	var white := _material(Color(0.88, 0.86, 0.72))
	var glass := _material(Color(0.12, 0.28, 0.38), 0.28)
	var trunk := _material(Color(0.25, 0.13, 0.07))
	var leaves := _material(Color(0.10, 0.30, 0.14))
	var building_colors := [
		_material(Color(0.62, 0.56, 0.43)),
		_material(Color(0.48, 0.54, 0.60)),
		_material(Color(0.67, 0.63, 0.54)),
		_material(Color(0.42, 0.48, 0.48)),
		_material(Color(0.70, 0.48, 0.31))
	]

	_box(self, "Ground and collision", Vector3(0, -0.55, 0), Vector3(240, 1, 240), grass)
	_box(self, "Main asphalt road", Vector3(0, 0.015, -8), Vector3(12, 0.08, 180), asphalt, false)
	_box(self, "Left pavement", Vector3(-7.4, 0.08, -8), Vector3(2.6, 0.22, 180), concrete, false)
	_box(self, "Right pavement", Vector3(7.4, 0.08, -8), Vector3(2.6, 0.22, 180), concrete, false)

	for z in range(-90, 80, 12):
		_box(self, "Road marking", Vector3(0, 0.07, float(z)), Vector3(0.22, 0.025, 5), white, false)

	for side in [-1, 1]:
		for i in range(8):
			var z := -68.0 + float(i) * 19.0
			var height := 8.0 + float((i * 7 + side * 3) % 5) * 2.2
			var width := 8.0 + float(i % 3) * 1.5
			var depth := 10.0
			var x := float(side) * (16.0 + float(i % 2) * 1.5)
			var building := _box(self, "City building %d %d" % [side, i], Vector3(x, height / 2.0, z), Vector3(width, height, depth), building_colors[i % building_colors.size()])
			_add_building_windows(building, width, height, depth, glass, side)

		for i in range(9):
			var z := -72.0 + float(i) * 18.0
			_add_tree(Vector3(float(side) * 10.0, 0.0, z), trunk, leaves)

	_add_city_gate(Vector3(0, 0, -88), white, glass)

func _add_building_windows(building: Node3D, width: float, height: float, depth: float, glass: Material, side: int) -> void:
	var floors := int(height / 3.0)
	for floor_index in range(floors):
		for column in range(2):
			var window := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(1.35, 1.25, 0.08)
			mesh.material = glass
			window.mesh = mesh
			var x := -width * 0.22 + float(column) * width * 0.44
			var y := -height / 2.0 + 2.0 + float(floor_index) * 3.0
			window.position = Vector3(x, y, depth / 2.0 + 0.055)
			building.add_child(window)

func _add_tree(position: Vector3, trunk: Material, leaves: Material) -> void:
	var tree := Node3D.new()
	tree.position = position
	add_child(tree)
	_cylinder(tree, "Tree trunk", Vector3(0, 1.2, 0), 0.22, 2.4, trunk)
	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.15
	sphere.height = 2.3
	sphere.material = leaves
	crown.mesh = sphere
	crown.position = Vector3(0, 3.0, 0)
	tree.add_child(crown)

func _add_city_gate(position: Vector3, stone: Material, glass: Material) -> void:
	_box(self, "City gate left pillar", position + Vector3(-5, 3, 0), Vector3(1.4, 6, 1.5), stone)
	_box(self, "City gate right pillar", position + Vector3(5, 3, 0), Vector3(1.4, 6, 1.5), stone)
	_box(self, "City gate top", position + Vector3(0, 5.8, 0), Vector3(11.4, 1.1, 1.5), stone)
	_box(self, "City gate sign", position + Vector3(0, 5.8, 0.82), Vector3(7.5, 0.7, 0.12), glass, false)

func _build_mobile_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MobileHUD"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	var title := Label.new()
	title.text = "KINGDOM EARTH  |  CITY TEST"
	title.position = Vector2(18, 16)
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.55))
	root.add_child(title)

	var hint := Label.new()
	hint.text = "Drag the right side to look around"
	hint.position = Vector2(18, 44)
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.9, 0.93, 1.0))
	root.add_child(hint)

	_add_move_button(root, "▲", Vector2(104, -202), "forward")
	_add_move_button(root, "▼", Vector2(104, -64), "back")
	_add_move_button(root, "◀", Vector2(34, -133), "left")
	_add_move_button(root, "▶", Vector2(174, -133), "right")

	var jump := Button.new()
	jump.text = "JUMP"
	jump.position = Vector2(-112, -112)
	jump.size = Vector2(92, 72)
	jump.anchor_left = 1.0
	jump.anchor_right = 1.0
	jump.anchor_top = 1.0
	jump.anchor_bottom = 1.0
	jump.add_theme_font_size_override("font_size", 18)
	jump.modulate = Color(1, 1, 1, 0.88)
	jump.button_down.connect(func(): player.jump_requested = true)
	root.add_child(jump)

func _add_move_button(root: Control, caption: String, offset: Vector2, direction: String) -> void:
	var button := Button.new()
	button.text = caption
	button.position = offset
	button.size = Vector2(64, 64)
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.add_theme_font_size_override("font_size", 24)
	button.modulate = Color(1, 1, 1, 0.82)
	button.button_down.connect(_set_direction.bind(direction, true))
	button.button_up.connect(_set_direction.bind(direction, false))
	root.add_child(button)

func _set_direction(direction: String, pressed: bool) -> void:
	held_directions[direction] = pressed
	var move := Vector2.ZERO
	if held_directions.get("left", false):
		move.x -= 1.0
	if held_directions.get("right", false):
		move.x += 1.0
	if held_directions.get("forward", false):
		move.y -= 1.0
	if held_directions.get("back", false):
		move.y += 1.0
	player.mobile_input = move.normalized()
