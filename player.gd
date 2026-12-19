extends CharacterBody3D

var speed := 6.0
var gravity := 18.0
var mouse_sensitivity := 0.002
var yaw := 0.0
var pitch := 0.0
var health := 100
var fire_cooldown := 0.0
var camera: Camera3D
var gun: MeshInstance3D
var hud: Label

func _ready():
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    var collider = CollisionShape3D.new()
    var capsule = CapsuleShape3D.new()
    capsule.height = 1.8
    capsule.radius = 0.35
    collider.shape = capsule
    collider.position.y = 0.9
    add_child(collider)
    camera = Camera3D.new()
    camera.position = Vector3(0, 1.55, 0)
    camera.current = true
    add_child(camera)
    gun = MeshInstance3D.new()
    var gmesh = BoxMesh.new()
    gmesh.size = Vector3(0.18, 0.16, 0.65)
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color("#20252b")
    mat.metallic = 0.8
    gmesh.material = mat
    gun.mesh = gmesh
    gun.position = Vector3(0.32, -0.28, -0.65)
    camera.add_child(gun)
    hud = Label.new()
    hud.position = Vector2(24, 24)
    hud.add_theme_font_size_override("font_size", 22)
    hud.text = "STORM ZERO  |  HP 100  |  AMMO ∞\nWASD 移动  鼠标瞄准  左键射击  ESC 释放鼠标"
    camera.add_child(hud)

func _unhandled_input(event):
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        yaw -= event.relative.x * mouse_sensitivity
        pitch = clamp(pitch - event.relative.y * mouse_sensitivity, -1.45, 1.45)
        rotation.y = yaw
        camera.rotation.x = pitch
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
        _shoot()
    if event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta):
    fire_cooldown = max(0.0, fire_cooldown - delta)
    var input_vec = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var custom = Vector3.ZERO
    if Input.is_key_pressed(KEY_W): custom.z -= 1
    if Input.is_key_pressed(KEY_S): custom.z += 1
    if Input.is_key_pressed(KEY_A): custom.x -= 1
    if Input.is_key_pressed(KEY_D): custom.x += 1
    var dir = (transform.basis * custom).normalized()
    velocity.x = dir.x * speed
    velocity.z = dir.z * speed
    if not is_on_floor(): velocity.y -= gravity * delta
    else: velocity.y = 0
    move_and_slide()

func _shoot():
    if fire_cooldown > 0: return
    fire_cooldown = 0.18
    var query = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position + -camera.global_transform.basis.z * 80)
    query.exclude = [self]
    var hit = get_world_3d().direct_space_state.intersect_ray(query)
    if hit and hit.collider.has_method("take_damage"):
        hit.collider.take_damage(34)
