extends CharacterBody3D

@export var acceleration: float = 18.0
@export var reverse_acceleration: float = 10.0
@export var max_speed: float = 22.0
@export var reverse_speed: float = 8.0
@export var steering_speed: float = 1.8
@export var drag: float = 8.0

var is_driving := false
var throttle_input := 0.0
var steering_input := 0.0
var speed := 0.0
var vehicle_camera: Camera3D

func _ready() -> void:
    _build_vehicle()
    _make_camera()

func _build_vehicle() -> void:
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(1.9, 1.0, 3.8)
    collision.shape = shape
    collision.position.y = 0.65
    add_child(collision)

    _add_box("Body", Vector3(0, 0.65, 0), Vector3(1.9, 0.55, 3.8), Color(0.72, 0.12, 0.08))
    _add_box("Cabin", Vector3(0, 1.18, -0.15), Vector3(1.55, 0.75, 1.8), Color(0.10, 0.20, 0.27))
    _add_box("Bonnet", Vector3(0, 0.98, -1.25), Vector3(1.65, 0.18, 0.9), Color(0.82, 0.16, 0.10))
    _add_box("FrontGlass", Vector3(0, 1.45, -0.98), Vector3(1.35, 0.48, 0.06), Color(0.28, 0.48, 0.58))
    _add_box("RearGlass", Vector3(0, 1.45, 0.72), Vector3(1.35, 0.48, 0.06), Color(0.28, 0.48, 0.58))
    for side in [-1.0, 1.0]:
        for z in [-1.25, 1.25]:
            var wheel := MeshInstance3D.new()
            var mesh := CylinderMesh.new()
            mesh.top_radius = 0.42
            mesh.bottom_radius = 0.42
            mesh.height = 0.28
            wheel.mesh = mesh
            wheel.position = Vector3(side * 0.98, 0.42, z)
            wheel.rotation.z = PI / 2.0
            var mat := StandardMaterial3D.new()
            mat.albedo_color = Color(0.035, 0.035, 0.04)
            wheel.material_override = mat
            add_child(wheel)

func _add_box(label: String, at: Vector3, dimensions: Vector3, tint: Color) -> void:
    var part := MeshInstance3D.new()
    part.name = label
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    part.mesh = mesh
    part.position = at
    var mat := StandardMaterial3D.new()
    mat.albedo_color = tint
    mat.roughness = 0.55
    part.material_override = mat
    add_child(part)

func _make_camera() -> void:
    vehicle_camera = Camera3D.new()
    vehicle_camera.position = Vector3(0, 4.0, 8.5)
    vehicle_camera.rotation_degrees = Vector3(-15, 0, 0)
    vehicle_camera.fov = 72
    add_child(vehicle_camera)

func set_driving(value: bool) -> void:
    is_driving = value
    vehicle_camera.current = value
    if not value:
        speed = 0.0
        throttle_input = 0.0
        steering_input = 0.0

func set_throttle(value: float) -> void:
    throttle_input = clampf(value, -1.0, 1.0)

func set_steering(value: float) -> void:
    steering_input = clampf(value, -1.0, 1.0)

func _physics_process(delta: float) -> void:
    if not is_driving:
        velocity = Vector3.ZERO
        return

    var throttle := throttle_input
    var steering := steering_input
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        throttle = 1.0
    elif Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        throttle = -1.0
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        steering = 1.0
    elif Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        steering = -1.0

    if throttle > 0.0:
        speed = move_toward(speed, max_speed, acceleration * delta)
    elif throttle < 0.0:
        speed = move_toward(speed, -reverse_speed, reverse_acceleration * delta)
    else:
        speed = move_toward(speed, 0.0, drag * delta)

    if absf(speed) > 0.4:
        rotation.y += steering * steering_speed * delta * signf(speed) * clampf(absf(speed) / 5.0, 0.25, 1.0)

    var forward := -global_transform.basis.z
    velocity.x = forward.x * speed
    velocity.z = forward.z * speed
    velocity.y -= 22.0 * delta
    if is_on_floor():
        velocity.y = -0.1
    move_and_slide()
