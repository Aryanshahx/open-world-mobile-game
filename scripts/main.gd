extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const VEHICLE_SCENE := preload("res://scenes/vehicle.tscn")

var city_materials: Array[StandardMaterial3D] = []

func _ready() -> void:
    # Keep a valid overview camera active while the world is being created.
    var startup_camera := Camera3D.new()
    startup_camera.name = "StartupCamera"
    startup_camera.position = Vector3(0, 14, 24)
    add_child(startup_camera)
    startup_camera.look_at(Vector3.ZERO, Vector3.UP)
    startup_camera.make_current()
    _setup_environment()
    _build_city()
    _spawn_city_life()
    var player = PLAYER_SCENE.instantiate()
    player.position = Vector3(0, 1.15, -4)
    add_child(player)
    var vehicle = VEHICLE_SCENE.instantiate()
    vehicle.position = Vector3(5, 0.15, -4)
    add_child(vehicle)
    _create_hud(player, vehicle)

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

func _create_hud(player: CharacterBody3D, vehicle: CharacterBody3D) -> void:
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

    var enter_button := Button.new()
    enter_button.text = "ENTER VEHICLE"
    enter_button.position = Vector2(18, 92)
    enter_button.custom_minimum_size = Vector2(190, 58)
    enter_button.add_theme_font_size_override("font_size", 20)
    layer.add_child(enter_button)
    enter_button.pressed.connect(func():
        if player.global_position.distance_to(vehicle.global_position) < 4.0:
            var entering := not vehicle.is_driving
            vehicle.set_driving(entering)
            player.set_in_vehicle(entering)
            enter_button.text = "EXIT VEHICLE" if entering else "ENTER VEHICLE"
    )

    var drive_hint := Label.new()
    drive_hint.text = "While driving: W/S accelerate & brake • A/D steer"
    drive_hint.position = Vector2(18, 158)
    drive_hint.add_theme_font_size_override("font_size", 16)
    layer.add_child(drive_hint)

    _add_drive_button(layer, vehicle, "▲", Vector2(-190, -190), "throttle", 1.0)
    _add_drive_button(layer, vehicle, "▼", Vector2(-190, -105), "throttle", -1.0)
    _add_drive_button(layer, vehicle, "◀", Vector2(-280, -105), "steering", 1.0)
    _add_drive_button(layer, vehicle, "▶", Vector2(-100, -105), "steering", -1.0)

func _add_drive_button(layer: CanvasLayer, vehicle: CharacterBody3D, caption: String, offset: Vector2, control: String, amount: float) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(76, 76)
    button.anchor_left = 1.0
    button.anchor_top = 1.0
    button.anchor_right = 1.0
    button.anchor_bottom = 1.0
    button.offset_left = offset.x
    button.offset_top = offset.y
    button.offset_right = offset.x + 76
    button.offset_bottom = offset.y + 76
    button.add_theme_font_size_override("font_size", 28)
    layer.add_child(button)
    if control == "throttle":
        button.button_down.connect(func(): vehicle.set_throttle(amount))
        button.button_up.connect(func(): vehicle.set_throttle(0.0))
    else:
        button.button_down.connect(func(): vehicle.set_steering(amount))
        button.button_up.connect(func(): vehicle.set_steering(0.0))


func _spawn_city_life() -> void:
    var rng := RandomNumberGenerator.new()
    rng.randomize()
    var pedestrian_colors := [
        Color(0.78, 0.28, 0.16), Color(0.16, 0.34, 0.78),
        Color(0.82, 0.66, 0.22), Color(0.22, 0.58, 0.38),
        Color(0.48, 0.28, 0.62)
    ]
    for i in range(18):
        var pedestrian := Node3D.new()
        pedestrian.name = "Pedestrian_%02d" % i
        var body := MeshInstance3D.new()
        var capsule := CapsuleMesh.new()
        capsule.radius = 0.28
        capsule.height = 1.55
        body.mesh = capsule
        var mat := _material(pedestrian_colors[i % pedestrian_colors.size()])
        body.material_override = mat
        body.position.y = 0.82
        pedestrian.add_child(body)
        var head := MeshInstance3D.new()
        var head_mesh := SphereMesh.new()
        head_mesh.radius = 0.22
        head_mesh.height = 0.44
        head.mesh = head_mesh
        head.position.y = 1.68
        head.material_override = _material(Color(0.72, 0.52, 0.38))
        pedestrian.add_child(head)
        var start_x := rng.randf_range(-82.0, 82.0)
        var start_z := rng.randf_range(-82.0, 82.0)
        pedestrian.position = Vector3(start_x, 0.0, start_z)
        pedestrian.set_meta("walk_direction", Vector3.RIGHT.rotated(Vector3.UP, rng.randf_range(0.0, TAU)))
        pedestrian.set_meta("walk_speed", rng.randf_range(0.65, 1.25))
        pedestrian.set_meta("turn_timer", rng.randf_range(1.0, 4.0))
        add_child(pedestrian)

    for i in range(10):
        var traffic_car := Node3D.new()
        traffic_car.name = "TrafficCar_%02d" % i
        var car_body := MeshInstance3D.new()
        var car_mesh := BoxMesh.new()
        car_mesh.size = Vector3(1.65, 0.65, 3.1)
        car_body.mesh = car_mesh
        car_body.position.y = 0.55
        car_body.material_override = _material(pedestrian_colors[(i + 2) % pedestrian_colors.size()], 0.45)
        traffic_car.add_child(car_body)
        var roof := MeshInstance3D.new()
        var roof_mesh := BoxMesh.new()
        roof_mesh.size = Vector3(1.35, 0.55, 1.5)
        roof.mesh = roof_mesh
        roof.position = Vector3(0, 1.08, 0.0)
        roof.material_override = _material(Color(0.12, 0.19, 0.23), 0.3)
        traffic_car.add_child(roof)
        var lane := -40.0 if i % 2 == 0 else -20.0
        traffic_car.position = Vector3(rng.randf_range(-90.0, 90.0), 0.0, lane)
        traffic_car.set_meta("traffic_speed", 5.0 + float(i % 4) * 1.2)
        traffic_car.set_meta("traffic_direction", 1.0 if i % 2 == 0 else -1.0)
        add_child(traffic_car)

func _process(delta: float) -> void:
    for child in get_children():
        if child.name.begins_with("Pedestrian_"):
            var direction: Vector3 = child.get_meta("walk_direction")
            var timer: float = float(child.get_meta("turn_timer")) - delta
            if timer <= 0.0:
                direction = Vector3.RIGHT.rotated(Vector3.UP, randf_range(0.0, TAU))
                timer = randf_range(1.5, 4.0)
                child.set_meta("walk_direction", direction)
            child.set_meta("turn_timer", timer)
            child.position += direction * float(child.get_meta("walk_speed")) * delta
            child.position.x = wrapf(child.position.x, -88.0, 88.0)
            child.position.z = wrapf(child.position.z, -88.0, 88.0)
            child.rotation.y = atan2(-direction.x, -direction.z)
        elif child.name.begins_with("TrafficCar_"):
            var direction_sign: float = float(child.get_meta("traffic_direction"))
            child.position.x += direction_sign * float(child.get_meta("traffic_speed")) * delta
            if child.position.x > 96.0:
                child.position.x = -96.0
            elif child.position.x < -96.0:
                child.position.x = 96.0
