extends Area3D

@export var amount := 24
var mesh: MeshInstance3D

func _ready():
    var shape_node := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 0.8
    shape_node.shape = shape
    add_child(shape_node)
    mesh = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.7, 0.45, 0.45)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("#e2b93f")
    mat.emission_enabled = true
    mat.emission = Color("#6b4c08")
    box.material = mat
    mesh.mesh = box
    mesh.position.y = 0.35
    add_child(mesh)
    body_entered.connect(_on_body_entered)

func _process(delta):
    rotate_y(delta)
    mesh.position.y = 0.35 + sin(Time.get_ticks_msec() * 0.004) * 0.08

func _on_body_entered(body):
    if body.has_method("add_ammo"):
        body.add_ammo(amount)
        queue_free()
