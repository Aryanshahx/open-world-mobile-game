extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")

var city_materials: Array[StandardMaterial3D] = []

func _ready() -> void:
    _setup_environment()
    _build_city()
    var player = PLAYER_SCENE.instantiate()
    player.position = Vector3(0, 1.15, -4)
    add_child(player)
    _create_hud()

func _material(color: Color, roughness := 0.9) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = roughness
    return mat

func _setup_environment() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.16, 0.34, 0.58)
    sky_mat.sky_horizon_color = Color(0.66, 0.78, 0.88)
    sky_mat.ground_bottom_color = Color(0.18, 0.22, 0.18)
    sky_mat.ground_horizon_color = Color(0.55, 0.62, 0.55)
    env.sky.sky_material = sky_mat
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.68, 0.72, 0.78)
    env.ambient_light_energy = 0.7
    world.environment = env
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

func _box(name: String, pos: Vector3, size: Vector3, mat: Material, solid := false) -> Node3D:
    var body: Node3D
    if solid:
        body = StaticBody3D.new()
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        body.add_child(collision)
    else:
        body = MeshInstance3D.new()
    body.name = name
    body.position = pos
    if body is MeshInstance3D:
        var mesh := BoxMesh.new()
        mesh.size = size
        body.mesh = mesh
        body.material_override = mat
    else:
        var visual := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = size
        visual.mesh = mesh
        visual.material_override = mat
        body.add_child(visual)
    add_child(body)
    return body

func _build_city() -> void:
    var grass := _material(Color(0.20, 0.34, 0.20))
    var asphalt := _material(Color(0.105, 0.12, 0.14))
    var pavement := _material(Color(0.48, 0.49, 0.46))
    var window_mat := _material(Color(0.20, 0.42, 0.55), 0.28)
    var trunk_mat := _material(Color(0.27, 0.16, 0.09))
    var leaf_mat := _material(Color(0.12, 0.32, 0.15))

    _box("Ground", Vector3(0, -0.3, 0), Vector3(190, 0.5, 190), grass, true)
    for i in range(-4, 5):
        var p := float(i) * 20.0
        _box("Road_NS", Vector3(p, 0.005, 0), Vector3(9, 0.08, 190), asphalt)
        _box("Road_EW", Vector3(0, 0.01, p), Vector3(190, 0.08, 9), asphalt)
        _box("Walkway", Vector3(p - 5.3, 0.07, 0), Vector3(1.5, 0.14, 190), pavement)
        _box("Walkway", Vector3(p + 5.3, 0.07, 0), Vector3(1.5, 0.14, 190), pavement)
        _box("Walkway", Vector3(0, 0.07, p - 5.3), Vector3(190, 0.14, 1.5), pavement)
        _box("Walkway", Vector3(0, 0.07, p + 5.3), Vector3(190, 0.14, 1.5), pavement)

    var facades := [
        Color(0.67, 0.61, 0.51), Color(0.48, 0.57, 0.63),
        Color(0.72, 0.69, 0.61), Color(0.55, 0.49, 0.44),
        Color(0.56, 0.64, 0.54)
    ]
    for x in range(-4, 5):
        for z in range(-4, 5):
            if x == 0 and z == 0:
                continue
            var h := 7.0 + float(abs(x * 13 + z * 7) % 14)
            var w := 7.0 + float(abs(x + z * 3) % 3)
            var facade := _material(facades[abs(x * 5 + z * 3) % facades.size()])
            var center := Vector3(float(x) * 20.0 + 10.0, h / 2.0, float(z) * 20.0 + 10.0)
            _box("Building", center, Vector3(w, h, w), facade, true)
            for floor in range(1, int(h / 2.0)):
                _box("Windows", Vector3(center.x, float(floor) * 2.0, center.z - w / 2.0 - 0.025), Vector3(w * 0.68, 0.75, 0.04), window_mat)

    _box("Park", Vector3(0, 0.025, 13), Vector3(15, 0.08, 9), grass)
    for i in range(7):
        var x := -6.0 + float(i) * 2.0
        _box("Tree_Trunk", Vector3(x, 1.1, 13), Vector3(0.35, 2.2, 0.35), trunk_mat)
        var crown := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 1.05
        sphere.height = 2.1
        crown.mesh = sphere
        crown.material_override = leaf_mat
        crown.position = Vector3(x, 2.6, 13)
        add_child(crown)

func _create_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var label := Label.new()
    label.text = "OPEN WORLD MOBILE  |  PROTOTYPE 01\nLeft side: move     Right side: look"
    label.position = Vector2(18, 16)
    label.add_theme_font_size_override("font_size", 22)
    label.add_theme_color_override("font_color", Color.WHITE)
    label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
    label.add_theme_constant_override("shadow_offset_x", 2)
    label.add_theme_constant_override("shadow_offset_y", 2)
    layer.add_child(label)
