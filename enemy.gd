extends CharacterBody3D

var target: Node3D
var health := 100
var speed := 2.0
var attack_timer := 0.0

func _ready():
    var shape = CollisionShape3D.new()
    var capsule = CapsuleShape3D.new()
    capsule.height = 2.0
    capsule.radius = 0.45
    shape.shape = capsule
    shape.position.y = 1
    add_child(shape)
    var mesh = MeshInstance3D.new()
    var cylinder = CylinderMesh.new()
    cylinder.height = 2.0
    cylinder.top_radius = 0.4
    cylinder.bottom_radius = 0.55
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color("#b5313d")
    mat.emission_enabled = true
    mat.emission = Color("#3b0b12")
    cylinder.material = mat
    mesh.mesh = cylinder
    mesh.position.y = 1
    add_child(mesh)
    var eye = OmniLight3D.new()
    eye.light_color = Color("#ff2038")
    eye.light_energy = 2.5
    eye.omni_range = 3
    eye.position.y = 1.5
    add_child(eye)

func _physics_process(delta):
    if not is_instance_valid(target): return
    var to_target = target.global_position - global_position
    if to_target.length() > 2.0:
        velocity = to_target.normalized() * speed
        move_and_slide()
        look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
    else:
        velocity = Vector3.ZERO
        attack_timer -= delta
        if attack_timer <= 0:
            attack_timer = 1.0
            if target.has_method("take_damage"): target.take_damage(10)

func take_damage(amount):
    health -= amount
    if health <= 0: queue_free()
