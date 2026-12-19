extends CharacterBody3D

var target: Node3D
var health := 100
var speed := 2.0
var patrol_speed := 1.2
var attack_timer := 0.0
var health_label: Label3D
var body_mesh: MeshInstance3D
var hit_flash := 0.0
var patrol_origin := Vector3.ZERO
var patrol_target := Vector3.ZERO
var state := "PATROL"
var alert_label: Label3D
var detection_range := 15.0
var enemy_type := "GUARD"

func _ready():
    add_to_group("enemies")
    if enemy_type == "RUSHER":
        health = 60
        speed = 3.8
        detection_range = 18.0
    elif enemy_type == "TANK":
        health = 220
        speed = 1.0
        detection_range = 12.0
    patrol_origin = global_position
    patrol_target = patrol_origin + Vector3(4, 0, 0)
    var shape := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.height = 2.0
    capsule.radius = 0.45
    shape.shape = capsule
    shape.position.y = 1.0
    add_child(shape)
    body_mesh = MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.height = 2.0
    cylinder.top_radius = 0.4
    cylinder.bottom_radius = 0.55
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("#b5313d")
    cylinder.material = mat
    body_mesh.mesh = cylinder
    body_mesh.position.y = 1.0
    add_child(body_mesh)
    health_label = Label3D.new()
    health_label.text = str(health)
    health_label.modulate = Color("#ff6677")
    health_label.position = Vector3(0, 2.5, 0)
    health_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(health_label)
    alert_label = Label3D.new()
    alert_label.text = ""
    alert_label.modulate = Color("#ffcc33")
    alert_label.position = Vector3(0, 3.0, 0)
    alert_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(alert_label)
    var eye_light := OmniLight3D.new()
    eye_light.light_color = Color("#ff304f")
    eye_light.light_energy = 3.0
    eye_light.omni_range = 4.0
    eye_light.position = Vector3(0, 1.8, -0.35)
    add_child(eye_light)

func _process(delta):
    if hit_flash > 0.0:
        hit_flash -= delta
        body_mesh.scale = Vector3(1.15, 1.15, 1.15)
    else:
        body_mesh.scale = Vector3.ONE

func _physics_process(delta):
    if not is_instance_valid(target):
        return
    var distance := global_position.distance_to(target.global_position)
    var visible := _has_line_of_sight()
    if distance <= detection_range and visible:
        state = "CHASE"
        alert_label.text = "!"
    elif state == "CHASE":
        alert_label.text = "?"
    elif distance > detection_range * 1.4:
        state = "PATROL"
        alert_label.text = ""
    if state == "PATROL":
        _patrol()
    else:
        _chase(delta)

func _patrol():
    var flat := patrol_target - global_position
    flat.y = 0
    if flat.length() < 0.5:
        patrol_target = patrol_origin + Vector3(-4 if patrol_target.x > patrol_origin.x else 4, 0, 0)
    else:
        velocity = flat.normalized() * patrol_speed
        move_and_slide()
        look_at(Vector3(patrol_target.x, global_position.y, patrol_target.z), Vector3.UP)

func _chase(delta):
    var to_target := target.global_position - global_position
    if to_target.length() > 2.0:
        velocity = to_target.normalized() * speed
        move_and_slide()
        look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
    else:
        velocity = Vector3.ZERO
        attack_timer -= delta
        if attack_timer <= 0.0:
            attack_timer = 1.0
            if target.has_method("take_damage"):
                target.take_damage(10)

func _has_line_of_sight() -> bool:
    var from := global_position + Vector3.UP
    var to := target.global_position + Vector3.UP
    var query := PhysicsRayQueryParameters3D.create(from, to)
    query.exclude = [self]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    return hit.is_empty() or hit.collider == target

func take_damage(amount):
    health -= amount
    hit_flash = 0.12
    velocity = -global_transform.basis.z * 2.0
    health_label.text = str(max(0, health))
    if health <= 0:
        queue_free()
