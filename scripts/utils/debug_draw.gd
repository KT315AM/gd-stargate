class_name DebugDraw
extends RefCounted

const META_DEBUG_MESH := &"debug_mesh"

static var _material: ShaderMaterial


static func clear(node: Node) -> void:
	var mesh_instance := _find_mesh_instance(node)
	if mesh_instance and mesh_instance.mesh is ImmediateMesh:
		(mesh_instance.mesh as ImmediateMesh).clear_surfaces()


# --- Node methods ---

static func draw_line(
	node: Node,
	start: Vector3,
	end: Vector3,
	color: Color = Color.RED,
	lifetime: float = 0.0,
	clear_mesh: bool = false
) -> void:
	var mesh := _get_or_create_mesh(node, lifetime, clear_mesh)
	draw_line_to_mesh(mesh, start, end, color)


static func draw_box(
	node: Node,
	center: Vector3,
	size: Vector3,
	color: Color = Color.WHITE,
	lifetime: float = 0.0,
	clear_mesh: bool = false
) -> void:
	var mesh := _get_or_create_mesh(node, lifetime, clear_mesh)
	draw_box_to_mesh(mesh, center, size, color)


static func draw_arc(
	node: Node,
	center: Vector3,
	radius: float,
	start_angle: float,
	end_angle: float,
	segments: int = 12,
	color: Color = Color.BLACK,
	lifetime: float = 0.0,
	clear_mesh: bool = false
) -> void:
	var mesh := _get_or_create_mesh(node, lifetime, clear_mesh)
	draw_arc_to_mesh(mesh, center, radius, start_angle, end_angle, segments, color)


static func draw_sphere(
	node: Node,
	center: Vector3,
	radius: float,
	segments: int = 24,
	color: Color = Color.BLACK,
	lifetime: float = 0.0,
	clear_mesh: bool = false
) -> void:
	var mesh := _get_or_create_mesh(node, lifetime, clear_mesh)
	draw_sphere_to_mesh(mesh, center, radius, segments, color)


# --- ImmediateMesh methods ---

static func draw_line_to_mesh(
	mesh: ImmediateMesh,
	start: Vector3,
	end: Vector3,
	color: Color = Color.RED
) -> void:
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	mesh.surface_set_color(color)
	mesh.surface_add_vertex(start)
	mesh.surface_add_vertex(end)
	mesh.surface_end()


static func draw_box_to_mesh(
	mesh: ImmediateMesh,
	center: Vector3,
	size: Vector3,
	color: Color = Color.WHITE
) -> void:
	var extents := size * 0.5
	var corners: Array[Vector3] = [
		center + Vector3(-extents.x, -extents.y, -extents.z),
		center + Vector3(extents.x, -extents.y, -extents.z),
		center + Vector3(extents.x, extents.y, -extents.z),
		center + Vector3(-extents.x, extents.y, -extents.z),
		center + Vector3(-extents.x, -extents.y, extents.z),
		center + Vector3(extents.x, -extents.y, extents.z),
		center + Vector3(extents.x, extents.y, extents.z),
		center + Vector3(-extents.x, extents.y, extents.z),
	]

	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	mesh.surface_set_color(color)

	# Bottom face
	_add_line(mesh, corners[0], corners[1])
	_add_line(mesh, corners[1], corners[5])
	_add_line(mesh, corners[5], corners[4])
	_add_line(mesh, corners[4], corners[0])
	# Top face
	_add_line(mesh, corners[3], corners[2])
	_add_line(mesh, corners[2], corners[6])
	_add_line(mesh, corners[6], corners[7])
	_add_line(mesh, corners[7], corners[3])
	# Vertical pillars
	_add_line(mesh, corners[0], corners[3])
	_add_line(mesh, corners[1], corners[2])
	_add_line(mesh, corners[4], corners[7])
	_add_line(mesh, corners[5], corners[6])

	mesh.surface_end()


static func draw_arc_to_mesh(
	mesh: ImmediateMesh,
	center: Vector3,
	radius: float,
	start_angle: float,
	end_angle: float,
	segments: int = 12,
	color: Color = Color.BLACK
) -> void:
	mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	mesh.surface_set_color(color)

	var first_point: Vector3
	var last_point: Vector3

	for i in range(segments + 1):
		var t := float(i) / float(segments)
		var angle := lerpf(start_angle, end_angle, t)
		var point := Vector3(
			center.x + cos(angle) * radius,
			center.y,
			center.z + sin(angle) * radius
		)
		if i == 0:
			first_point = point
		if i == segments:
			last_point = point
		mesh.surface_add_vertex(point)

	mesh.surface_end()

	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	mesh.surface_set_color(color)
	_add_line(mesh, center, first_point)
	_add_line(mesh, center, last_point)
	mesh.surface_end()


static func draw_sphere_to_mesh(
	mesh: ImmediateMesh,
	center: Vector3,
	radius: float,
	segments: int = 24,
	color: Color = Color.BLACK
) -> void:
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	mesh.surface_set_color(color)

	for plane in 3:
		for i in segments:
			var angle_start := TAU * float(i) / float(segments)
			var angle_end := TAU * float(i + 1) / float(segments)
			var point_start: Vector3
			var point_end: Vector3

			match plane:
				0:
					point_start = center + Vector3(cos(angle_start), 0.0, sin(angle_start)) * radius
					point_end = center + Vector3(cos(angle_end), 0.0, sin(angle_end)) * radius
				1:
					point_start = center + Vector3(cos(angle_start), sin(angle_start), 0.0) * radius
					point_end = center + Vector3(cos(angle_end), sin(angle_end), 0.0) * radius
				2:
					point_start = center + Vector3(0.0, cos(angle_start), sin(angle_start)) * radius
					point_end = center + Vector3(0.0, cos(angle_end), sin(angle_end)) * radius

			_add_line(mesh, point_start, point_end)

	mesh.surface_end()


# --- Internal methods ---

static func _add_line(mesh: ImmediateMesh, start: Vector3, end: Vector3) -> void:
	mesh.surface_add_vertex(start)
	mesh.surface_add_vertex(end)


static func _find_mesh_instance(node: Node) -> MeshInstance3D:
	if not is_instance_valid(node) or not node.has_meta(META_DEBUG_MESH):
		return null

	var meta_val: Variant = node.get_meta(META_DEBUG_MESH)
	if is_instance_valid(meta_val) and meta_val is MeshInstance3D:
		return meta_val as MeshInstance3D

	node.remove_meta(META_DEBUG_MESH)
	return null


static func _get_or_create_mesh(node: Node, lifetime: float, clear_mesh: bool) -> ImmediateMesh:
	var oneshot := lifetime > 0.0
	var mesh_instance := _find_mesh_instance(node) if not oneshot else null

	if mesh_instance == null:
		mesh_instance = MeshInstance3D.new()
		mesh_instance.mesh = ImmediateMesh.new()
		mesh_instance.material_override = _get_material()
		mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		if not oneshot:
			node.set_meta(META_DEBUG_MESH, mesh_instance)
		
		node.add_child(mesh_instance)

	var immediate_mesh := mesh_instance.mesh as ImmediateMesh
	if clear_mesh:
		immediate_mesh.clear_surfaces()

	if oneshot and node.is_inside_tree():
		node.get_tree().create_timer(lifetime).timeout.connect(
			func() -> void:
				if is_instance_valid(mesh_instance):
					mesh_instance.queue_free()
				if is_instance_valid(node) and node.has_meta(META_DEBUG_MESH):
					if node.get_meta(META_DEBUG_MESH) == mesh_instance:
						node.remove_meta(META_DEBUG_MESH)
		)

	return immediate_mesh


static func _get_material() -> ShaderMaterial:
	if _material == null:
		var shader := Shader.new()
		shader.code = """
			shader_type spatial;
			render_mode unshaded, depth_test_disabled;

			void fragment() {
				ALBEDO = COLOR.rgb;
			}
		"""
		_material = ShaderMaterial.new()
		_material.shader = shader

	return _material
