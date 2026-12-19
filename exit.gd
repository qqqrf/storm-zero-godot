extends Area3D

func _ready():
    var shape_node := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(3, 2, 2)
    shape_node.shape = shape
    add_child(shape_node)
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(3, 2, 0.2)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("#ffd34e")
    mat.emission_enabled = true
    mat.emission = Color("#8a5f00")
    box.material = mat
    mesh.mesh = box
    mesh.position.y = 1
    add_child(mesh)
    body_entered.connect(_on_body_entered)

func _on_body_entered(body):
    if body.has_method("reach_exit"):
        body.reach_exit()
