extends Node

const DEFAULT_SCENE: String = "res://basics/script_and_node/spinner.tscn"
const CAMERA_SCRIPT: String = "res://tools/demo_camera.gd"
const PAINTED: Array[String] = ["color", "default_color", "theme_override_colors/font_color"]
const THEME_QUERY: String = (
	"(() => { try { return window.parent.document.documentElement.dataset.theme || 'dark'; }"
	+ " catch (error) { return 'dark'; } })()"
)

var light_background: Color = Color("#fdf4e3")
var dark_colors: Dictionary[String, Color] = {
	"fdf4e3": Color("#27211b"),
	"f4e4c9": Color("#1c1814"),
	"2b211c": Color("#a08f7c"),
	"7d6a5a": Color("#a08f7c"),
	"e8552f": Color("#ee6a42"),
	"c8a6dc": Color("#b39bd1"),
}
var painted: Array[Dictionary] = []
var known: Dictionary[Object, bool] = {}
var dark: bool = false
var applied: bool = false
var debug_view: bool = false


func _ready() -> void:
	var path: String = DEFAULT_SCENE
	if OS.has_feature("web"):
		var requested: String = str(
			JavaScriptBridge.eval("new URLSearchParams(window.location.search).get('scene') || ''")
		)
		if requested != "":
			path = "res://%s.tscn" % requested
	if not ResourceLoader.exists(path):
		push_error("Scene not found: %s" % path)
		return
	var scene: PackedScene = load(path)
	var demo: Node = scene.instantiate()
	add_child(demo)
	if not (demo is Node3D or demo is Camera2D) and demo.find_children("*", "Camera2D").is_empty():
		add_camera()
	if OS.has_feature("web"):
		collect_colors(demo)
		get_tree().node_added.connect(_on_node_added)
		sync_theme()
		var timer := Timer.new()
		timer.wait_time = 0.3
		timer.autostart = true
		timer.timeout.connect(sync_theme)
		timer.timeout.connect(sync_debug)
		add_child(timer)


func add_camera() -> void:
	var camera := Camera2D.new()
	camera.set_script(load(CAMERA_SCRIPT))
	camera.position = get_viewport().get_visible_rect().size / 2
	add_child(camera)
	camera.make_current()


func collect_colors(node: Node) -> void:
	for property: String in PAINTED:
		var value: Variant = node.get(property)
		if value is Color:
			painted.append({"node": node, "property": property, "light": value})
	if node is Control and (node as Control).theme:
		collect_theme((node as Control).theme)
	collect_materials(node)
	for child: Node in node.get_children():
		collect_colors(child)


func collect_materials(node: Node) -> void:
	var materials: Array[Material] = []
	if node is GeometryInstance3D:
		materials.append((node as GeometryInstance3D).material_override)
	if node is MeshInstance3D and (node as MeshInstance3D).mesh is PrimitiveMesh:
		materials.append(((node as MeshInstance3D).mesh as PrimitiveMesh).material)
	if node is CSGPrimitive3D:
		materials.append((node as CSGPrimitive3D).material)
	if node is GridMap and (node as GridMap).mesh_library:
		var library: MeshLibrary = (node as GridMap).mesh_library
		for item: int in library.get_item_list():
			var mesh: PrimitiveMesh = library.get_item_mesh(item) as PrimitiveMesh
			if mesh:
				materials.append(mesh.material)
	for material: Material in materials:
		if material is BaseMaterial3D and not known.has(material):
			known[material] = true
			painted.append({"node": material, "property": "albedo_color", "light": material.get("albedo_color")})
	if node is WorldEnvironment and (node as WorldEnvironment).environment:
		var environment: Environment = (node as WorldEnvironment).environment
		if not known.has(environment):
			known[environment] = true
			painted.append({"node": environment, "property": "background_color", "light": environment.background_color})


func collect_theme(theme: Theme) -> void:
	for type: String in theme.get_type_list():
		for color_name: String in theme.get_color_list(type):
			var path: String = "%s/colors/%s" % [type, color_name]
			painted.append({"node": theme, "property": path, "light": theme.get(path)})
		for style_name: String in theme.get_stylebox_list(type):
			var style: StyleBox = theme.get_stylebox(style_name, type)
			if style is StyleBoxFlat:
				for property: String in ["bg_color", "border_color"]:
					painted.append({"node": style, "property": property, "light": style.get(property)})


func sync_theme() -> void:
	var wanted: bool = str(JavaScriptBridge.eval(THEME_QUERY)) != "light"
	if applied and wanted == dark:
		return
	dark = wanted
	applied = true
	RenderingServer.set_default_clear_color(themed(light_background))
	for index: int in range(painted.size() - 1, -1, -1):
		var node: Variant = painted[index]["node"]
		if not is_instance_valid(node):
			painted.remove_at(index)
			continue
		(node as Object).set(painted[index]["property"], themed(painted[index]["light"]))


func themed(color: Color) -> Color:
	if not dark:
		return color
	var mapped: Color = dark_colors.get(color.to_html(false), color)
	return mapped


func sync_debug() -> void:
	var wanted: bool = JavaScriptBridge.eval("window.godotDebug === true ? 1 : 0") == 1
	if wanted == debug_view:
		return
	debug_view = wanted
	Engine.set_meta("debug_view", debug_view)
	get_tree().call_group("debug_view", "set_debug_view", debug_view)


func _on_node_added(node: Node) -> void:
	var first: int = painted.size()
	collect_materials(node)
	for index: int in range(first, painted.size()):
		(painted[index]["node"] as Object).set(painted[index]["property"], themed(painted[index]["light"]))
	for property: String in PAINTED:
		var value: Variant = node.get(property)
		if value is Color:
			painted.append({"node": node, "property": property, "light": value})
			node.set(property, themed(value))
