extends CharacterBody3D

@export var walk_speed: float = 4.5
@export var run_speed: float = 7.5
@export var acceleration: float = 14.0
@export var gravity: float = 22.0
@export var mouse_sensitivity: float = 0.004
@export var touch_look_sensitivity: float = 0.006

var camera_yaw := 0.0
var camera_pitch := -0.12
var move_touch_id := -1
var look_touch_id := -1
var move_touch_origin := Vector2.ZERO
var move_touch_vector := Vector2.ZERO
var is_running := false
var in_vehicle := false

var camera_pivot: Node3D
var camera: Camera3D

func _ready() -> void:
    _make_character()
    _make_camera()
    _make_mobile_hint()

func _make_character() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.9
    collision.shape = capsule
    add_child(collision)

    var visual := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.42
    mesh.height = 1.9
    visual.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.32, 0.78)
    visual.material_override = mat
    add_child(visual)

func _make_camera() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.35, 0)
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 2.8, 7.0)
    camera.fov = 68
    camera_pivot.add_child(camera)
    camera.rotation.x = -0.38
    camera.make_current()
    _update_camera_rotation()

func _make_mobile_hint() -> void:
    pass

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        camera_yaw -= event.relative.x * mouse_sensitivity
        camera_pitch = clamp(camera_pitch - event.relative.y * mouse_sensitivity, -0.75, 0.35)
        _update_camera_rotation()
    elif event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < get_viewport().get_visible_rect().size.x * 0.5 and move_touch_id == -1:
                move_touch_id = event.index
                move_touch_origin = event.position
                move_touch_vector = Vector2.ZERO
            elif event.position.x >= get_viewport().get_visible_rect().size.x * 0.5 and look_touch_id == -1:
                look_touch_id = event.index
        else:
            if event.index == move_touch_id:
                move_touch_id = -1
                move_touch_vector = Vector2.ZERO
            if event.index == look_touch_id:
                look_touch_id = -1
    elif event is InputEventScreenDrag:
        if event.index == move_touch_id:
            move_touch_vector = ((event.position - move_touch_origin) / 75.0).limit_length(1.0)
        elif event.index == look_touch_id:
            camera_yaw -= event.relative.x * touch_look_sensitivity
            camera_pitch = clamp(camera_pitch - event.relative.y * touch_look_sensitivity, -0.75, 0.35)
            _update_camera_rotation()

func set_in_vehicle(value: bool) -> void:
    in_vehicle = value
    visible = not value
    set_physics_process(not value)
    if camera:
        camera.current = not value

func _physics_process(delta: float) -> void:
    if in_vehicle:
        return
    var input_vector := Vector2(
        float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
        float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) - float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
    )
    if move_touch_vector.length() > 0.04:
        input_vector = move_touch_vector
    input_vector = input_vector.limit_length(1.0)

    var basis := Basis(Vector3.UP, camera_yaw)
    var direction := (basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
    var speed := run_speed if Input.is_key_pressed(KEY_SHIFT) or is_running else walk_speed
    var target_velocity := direction * speed
    velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = -0.1

    if direction.length() > 0.05:
        rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)
    move_and_slide()

func _update_camera_rotation() -> void:
    if camera_pivot:
        camera_pivot.rotation.y = camera_yaw
        camera.rotation.x = camera_pitch

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
