@tool
extends Node3D

@export var length: float = 600.0
@export var step: float = 3.0
@export var base_half_width: float = 9.0
@export var width_variation_a: float = 2.5
@export var width_variation_b: float = 1.2
@export var meander_a: float = 5.0
@export var meander_b: float = 1.5
@export var water_y: float = 0.05
@export var bank_width: float = 3.2
@export var bank_height: float = 0.35
@export var cross_sections: int = 8
@export var rebuild: bool = false:
	set(value):
		if value:
			build()
		rebuild = false


func _ready() -> void:
	build()


func build() -> void:
	var water := get_node_or_null("WaterSurface") as MeshInstance3D
	var left := get_node_or_null("BankLeft") as MeshInstance3D
	var right := get_node_or_null("BankRight") as MeshInstance3D
	if water == null or left == null or right == null:
		return
	water.mesh = build_water_mesh()
	left.mesh = build_bank_mesh(-1.0)
	right.mesh = build_bank_mesh(1.0)
	var bed := get_node_or_null("Riverbed") as MeshInstance3D
	if bed:
		bed.mesh = build_bed_mesh()


func center_at(x: float) -> Vector3:
	var z := meander_a * sin(x * 0.021) + meander_b * sin(x * 0.057 + 1.7)
	return Vector3(x, 0.0, z)


func half_width_at(x: float) -> float:
	return base_half_width + width_variation_a * sin(x * 0.034 + 0.4) + width_variation_b * sin(x * 0.09 + 2.1)


func side_normal(x: float) -> Vector3:
	var t := (center_at(x + 0.5) - center_at(x - 0.5)).normalized()
	return Vector3(-t.z, 0.0, t.x)


func build_water_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var columns := cross_sections
	var half_len := length * 0.5
	var sample_count := int(length / step) + 1
	var rows: Array = []
	for i in sample_count:
		var x := -half_len + float(i) * step
		var cx := center_at(x)
		var n := side_normal(x)
		var hw := half_width_at(x)
		var row: Array = []
		for c in columns + 1:
			var s := float(c) / float(columns) * 2.0 - 1.0
			var pos := cx + n * (s * hw)
			var shore := absf(s)
			pos.y = water_y - 0.12 * pow(shore, 4.0)
			var uv := Vector2(x * 0.08, float(c) / float(columns))
			var uv2 := Vector2(shore, 0.0)
			row.append({"pos": pos, "uv": uv, "uv2": uv2})
		rows.append(row)
	for i in sample_count - 1:
		for c in columns:
			var a: Dictionary = rows[i][c]
			var b: Dictionary = rows[i][c + 1]
			var d: Dictionary = rows[i + 1][c]
			var e: Dictionary = rows[i + 1][c + 1]
			for v in [a, d, b, b, d, e]:
				st.set_uv(v["uv"])
				st.set_uv2(v["uv2"])
				st.add_vertex(v["pos"])
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func build_bank_mesh(side: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_len := length * 0.5
	var sample_count := int(length / step) + 1
	var profile := [
		{"offset": -0.4, "height": -0.4, "color": Color(0.2, 0.17, 0.13)},
		{"offset": 0.9, "height": -0.04, "color": Color(0.33, 0.26, 0.17)},
		{"offset": bank_width * 0.55, "height": bank_height * 0.5, "color": Color(0.37, 0.44, 0.25)},
		{"offset": bank_width, "height": bank_height, "color": Color(0.3, 0.44, 0.23)}
	]
	var rows: Array = []
	for i in sample_count:
		var x := -half_len + float(i) * step
		var cx := center_at(x)
		var n := side_normal(x)
		var hw := half_width_at(x)
		var shape_var := 1.0 + 0.18 * sin(x * 0.11 + side * 1.3) + 0.08 * sin(x * 0.27)
		var rise := 0.04 * sin(x * 0.13 + side)
		var row: Array = []
		for p in profile:
			var offset: float = p["offset"]
			var lateral := hw + offset * shape_var
			var pos := cx + n * (side * lateral)
			pos.y = water_y + p["height"] + rise
			row.append({"pos": pos, "color": p["color"], "uv": Vector2(pos.x * 0.15, pos.z * 0.15)})
		rows.append(row)
	for i in sample_count - 1:
		for c in profile.size() - 1:
			var a: Dictionary = rows[i][c]
			var b: Dictionary = rows[i][c + 1]
			var d: Dictionary = rows[i + 1][c]
			var e: Dictionary = rows[i + 1][c + 1]
			var order = [a, b, d, b, e, d] if side < 0.0 else [a, d, b, b, d, e]
			for v in order:
				st.set_color(v["color"])
				st.set_uv(v["uv"])
				st.add_vertex(v["pos"])
	st.generate_normals()
	return st.commit()


func build_bed_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_len := length * 0.5
	var sample_count := int(length / step) + 1
	var rows: Array = []
	for i in sample_count:
		var x := -half_len + float(i) * step
		var cx := center_at(x)
		var n := side_normal(x)
		var hw := half_width_at(x) + 0.4
		var row: Array = []
		for s: float in [-1.0, 0.0, 1.0]:
			var pos: Vector3 = cx + n * (s * hw)
			pos.y = water_y - 0.7
			row.append(pos)
		rows.append(row)
	for i in sample_count - 1:
		for c in 2:
			var a: Vector3 = rows[i][c]
			var b: Vector3 = rows[i][c + 1]
			var d: Vector3 = rows[i + 1][c]
			var e: Vector3 = rows[i + 1][c + 1]
			for v in [a, d, b, b, d, e]:
				st.add_vertex(v)
	st.generate_normals()
	return st.commit()
