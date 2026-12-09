extends Node3D

@export var scenes: Array[PackedScene] = []
@export var materials: Array[Material] = []


func _ready() -> void:
	await get_tree().process_frame
	var camera: Camera3D = get_viewport().get_camera_3d()
	var spot: Vector3 = camera.global_position - camera.global_basis.z * 3.0
	var made: Array[Node3D] = []
	for scene: PackedScene in scenes:
		var node: Node3D = scene.instantiate()
		add_child(node)
		node.global_position = spot
		for child: Node in [node] + node.find_children("*", "CPUParticles3D"):
			var particles: CPUParticles3D = child as CPUParticles3D
			if particles:
				particles.emitting = true
		made.append(node)
	for material: Material in materials:
		for overlay: bool in [false, true]:
			var mesh: MeshInstance3D = MeshInstance3D.new()
			mesh.mesh = QuadMesh.new()
			if overlay:
				mesh.material_overlay = material
			else:
				mesh.material_override = material
			add_child(mesh)
			mesh.global_position = spot
			made.append(mesh)
	for frame: int in 3:
		await get_tree().process_frame
	for node: Node3D in made:
		if is_instance_valid(node):
			node.queue_free()
