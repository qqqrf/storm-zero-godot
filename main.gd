extends Node3D
const PlayerScript = preload("res://player.gd")
const EnemyScript = preload("res://enemy.gd")
const AmmoScript = preload("res://ammo.gd")
const ExitScript = preload("res://exit.gd")
var spawn_points = [Vector3(-10,1,-12), Vector3(10,1,-26), Vector3(-9,1,-44)]
var spawn_timer := 20.0

func _ready():
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_COLOR
    e.background_color = Color("#06121d")
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color("#39718c")
    e.ambient_light_energy = 0.35
    e.fog_enabled = true
    e.fog_light_color = Color("#16394a")
    e.fog_density = 0.018
    env.environment = e
    add_child(env)
    _box(Vector3(0, -0.5, -12), Vector3(28, 1, 50), Color("#101c25"))
    _box(Vector3(-14, 3, -12), Vector3(1, 7, 50), Color("#182c38"))
    _box(Vector3(14, 3, -12), Vector3(1, 7, 50), Color("#182c38"))
    for z in [-4.0, -16.0, -28.0, -40.0, -52.0]:
        _box(Vector3(-10, 3, z), Vector3(1.2, 6, 1.2), Color("#263d48"))
        _box(Vector3(10, 3, z), Vector3(1.2, 6, 1.2), Color("#263d48"))
        _box(Vector3(0, 6, z), Vector3(22, 1.0, 1.2), Color("#263d48"))
        _neon(Vector3(-9.2, 4.8, z), Color("#27d8ff"))
        _neon(Vector3(9.2, 4.8, z), Color("#ff4e62"))
    for z in [-8.0, -22.0, -36.0, -50.0]:
        _box(Vector3(0, 1.2, z), Vector3(5, 2.4, 0.6), Color("#253c46"))
    for z in [-5.0, -18.0, -31.0, -45.0, -58.0]:
        var light := OmniLight3D.new()
        light.position = Vector3(0, 5, z)
        light.light_color = Color("#ff7040")
        light.light_energy = 5.0
        light.omni_range = 12.0
        add_child(light)
    var player := CharacterBody3D.new()
    player.set_script(PlayerScript)
    player.position = Vector3(0, 1.2, 8)
    add_child(player)
    var enemy_data = [[Vector3(-8,1,-10),"GUARD"],[Vector3(8,1,-18),"RUSHER"],[Vector3(0,1,-30),"TANK"],[Vector3(-9,1,-42),"GUARD"],[Vector3(9,1,-48),"RUSHER"]]
    for data in enemy_data:
        var enemy := CharacterBody3D.new()
        enemy.set_script(EnemyScript)
        enemy.position = data[0]
        enemy.enemy_type = data[1]
        enemy.target = player
        add_child(enemy)
    for pos in [Vector3(7, 0.5, 2), Vector3(-7, 0.5, -24), Vector3(6, 0.5, -38)]:
        var pickup := Area3D.new()
        pickup.set_script(AmmoScript)
        pickup.position = pos
        add_child(pickup)
    var exit := Area3D.new()
    exit.set_script(ExitScript)
    exit.position = Vector3(0, 1, -58)
    add_child(exit)
    var rain := GPUParticles3D.new()
    rain.amount = 900
    rain.lifetime = 1.6
    rain.position = Vector3(0, 10, -12)
    var pm := ParticleProcessMaterial.new()
    pm.direction = Vector3(0, -1, 0)
    pm.initial_velocity_min = 18.0
    pm.initial_velocity_max = 25.0
    pm.gravity = Vector3(0, -5, 0)
    rain.process_material = pm
    var drop := BoxMesh.new()
    drop.size = Vector3(0.015, 0.35, 0.015)
    rain.draw_pass_1 = drop
    add_child(rain)
    var imported_assets: Array = []
    _load_assets("res://assets", imported_assets)

func _neon(pos: Vector3, color: Color):
    var light := OmniLight3D.new()
    light.position = pos
    light.light_color = color
    light.light_energy = 3.5
    light.omni_range = 8.0
    add_child(light)
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.15, 1.6, 0.15)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.emission_enabled = true
    mat.emission = color
    box.material = mat
    mesh.mesh = box
    mesh.position = pos
    add_child(mesh)

func _box(pos: Vector3, size: Vector3, color: Color):
    var body := StaticBody3D.new()
    body.position = pos
    var shape_node := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    shape_node.shape = shape
    body.add_child(shape_node)
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    box.material = mat
    mesh.mesh = box
    body.add_child(mesh)
    add_child(body)

func _spawn_reinforcement():
    var player = get_node_or_null("Player")
    if not player: return
    var enemy = CharacterBody3D.new()
    enemy.set_script(EnemyScript)
    enemy.enemy_type = "RUSHER"
    enemy.position = spawn_points[randi() % spawn_points.size()]
    enemy.target = player
    add_child(enemy)


func _load_assets(path: String, imported: Array):
    if imported.size() >= 8:
        return
    var dir := DirAccess.open(path)
    if dir == null:
        return
    dir.list_dir_begin()
    var file_name := dir.get_next()
    while file_name != "":
        if file_name != "." and file_name != "..":
            var full_path := path + "/" + file_name
            if dir.current_is_dir():
                _load_assets(full_path, imported)
            elif (file_name.to_lower().ends_with(".glb") or file_name.to_lower().ends_with(".gltf") or file_name.to_lower().ends_with(".tscn")) and imported.size() < 8:
                var resource = load(full_path)
                if resource is PackedScene:
                    var instance = resource.instantiate()
                    instance.position = Vector3((imported.size() % 4) * 5.0 - 7.5, 0.0, -10.0 - floor(float(imported.size()) / 4.0) * 8.0)
                    add_child(instance)
                    imported.append(instance)
        file_name = dir.get_next()
    dir.list_dir_end()
