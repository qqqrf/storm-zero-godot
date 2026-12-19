extends CharacterBody3D

var target: Node3D
var health := 100
var speed := 2.0
var attack_timer := 0.0
var health_label: Label3D
var body_mesh: MeshInstance3D
var hit_flash := 0.0

func _ready():
    add_to_group("enemies")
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
    health_label.text = "100"
    health_label.modulate = Color("#ff6677")
    health_label.position = Vector3(0, 2.5, 0)
    health_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(health_label)

func _process(delta):
    if hit_flash > 0.0:
        hit_flash -= delta
        body_mesh.scale = Vector3(1.15,1.15,1.15)
    else:
        body_mesh.scale = Vector3.ONE

func _physics_process(delta):
    if not is_instance_valid(target):
        return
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

func take_damage(amount):
    health -= amount
    hit_flash = 0.12
    velocity = -global_transform.basis.z * 2.0
    health_label.text = str(max(0, health))
    if health <= 0:
        queue_free()
