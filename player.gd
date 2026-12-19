extends CharacterBody3D

var speed := 6.0
var gravity := 18.0
var mouse_sensitivity := 0.002
var yaw := 0.0
var pitch := 0.0
var health := 100
var ammo := 12
var reserve_ammo := 48
var weapon_index := 0
var weapons = [{"name":"CARBINE","mag":12,"damage":34,"cooldown":0.18},{"name":"SMG","mag":30,"damage":14,"cooldown":0.07}]
var pickup_message := ""
var pickup_message_time := 0.0
var fire_cooldown := 0.0
var reloading := false
var camera: Camera3D
var gun: MeshInstance3D
var hud: Label
var ended := false
var cover_hint := ""
var map_area := "SECTOR A: OUTER TUNNEL"
var minimap
var nav_label: Label
var objective := "OBJECTIVE: ELIMINATE ALL HOSTILES"
var shot_sound: AudioStreamPlayer
var reload_sound: AudioStreamPlayer
var footstep_timer := 0.0
var was_moving := false

func _ready():
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    var collider := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.height = 1.8
    capsule.radius = 0.35
    collider.shape = capsule
    collider.position.y = 0.9
    add_child(collider)
    camera = Camera3D.new()
    camera.position = Vector3(0, 1.55, 0)
    camera.current = true
    add_child(camera)
    var gun = MeshInstance3D.new()
    var gun_mesh = BoxMesh.new()
    gun_mesh.size = Vector3(0.18, 0.16, 0.65)
    gun.mesh = gun_mesh
    gun.position = Vector3(0.32, -0.28, -0.65)
    var barrel := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 0.045
    cylinder.bottom_radius = 0.065
    cylinder.height = 0.5
    barrel.mesh = cylinder
    barrel.rotation_degrees.x = 90
    barrel.position = Vector3(0, 0, -0.48)
    gun.add_child(barrel)
    var sight := MeshInstance3D.new()
    var sight_box := BoxMesh.new()
    sight_box.size = Vector3(0.05, 0.12, 0.16)
    sight.mesh = sight_box
    sight.position = Vector3(0, 0.12, -0.18)
    gun.add_child(sight)
    camera.add_child(gun)
    self.gun = gun
    shot_sound = _make_sound(110.0, 0.08)
    reload_sound = _make_sound(70.0, 0.16)
    minimap = preload("res://minimap.gd").new()
    minimap.player = self
    minimap.position = Vector2(1040, 24)
    camera.add_child(minimap)
    nav_label = Label.new()
    nav_label.position = Vector2(520, 610)
    nav_label.add_theme_font_size_override("font_size", 26)
    camera.add_child(nav_label)
    hud = Label.new()
    hud.position = Vector2(24, 24)
    hud.add_theme_font_size_override("font_size", 22)
    camera.add_child(hud)
    _update_hud()

func _unhandled_input(event):
    if event is InputEventKey and event.pressed and event.keycode == KEY_F5:
        get_tree().reload_current_scene()
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        yaw -= event.relative.x * mouse_sensitivity
        pitch = clamp(pitch - event.relative.y * mouse_sensitivity, -1.45, 1.45)
        rotation.y = yaw
        camera.rotation.x = pitch
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
        _shoot()
    if event is InputEventKey and event.pressed:
        if event.keycode == KEY_ESCAPE:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
            var menu = get_node_or_null("/root/StormZero/Menu")
            if menu: menu.toggle_pause()
        if event.keycode == KEY_Q:
            _switch_weapon()
        if event.keycode == KEY_F6:
            _save_game()
        if event.keycode == KEY_F7:
            _load_game()
        if event.keycode == KEY_R:
            _reload()

func _physics_process(delta):
    if ended:
        return
    fire_cooldown = max(0.0, fire_cooldown - delta)
    var custom := Vector3.ZERO
    if Input.is_key_pressed(KEY_W): custom.z -= 1.0
    if Input.is_key_pressed(KEY_S): custom.z += 1.0
    if Input.is_key_pressed(KEY_A): custom.x -= 1.0
    if Input.is_key_pressed(KEY_D): custom.x += 1.0
    var direction := (transform.basis * custom).normalized()
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0
    move_and_slide()
    var moving := Vector2(velocity.x, velocity.z).length() > 0.5 and is_on_floor()
    footstep_timer -= delta
    if moving and footstep_timer <= 0.0:
        footstep_timer = 0.38
        _play_tone(shot_sound, 55.0, 0.04, 0.12)
    pickup_message_time = max(0.0, pickup_message_time - delta)
    _update_cover_hint()
    _update_navigation()
    _update_hud()
    if get_tree().get_nodes_in_group("enemies").is_empty():
        _finish("MISSION COMPLETE")

func _update_cover_hint():
    if not camera: return
    var from := camera.global_position
    var to := from + -camera.global_transform.basis.z * 3.0
    var query := PhysicsRayQueryParameters3D.create(from, to)
    query.exclude = [self]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    cover_hint = "COVER AVAILABLE" if not hit.is_empty() and hit.collider is StaticBody3D else ""

func add_ammo(amount: int):
    reserve_ammo += amount
    pickup_message = "弹药补给 +%d" % amount
    pickup_message_time = 2.0

func _shoot():
    if reloading or fire_cooldown > 0.0 or ammo <= 0:
        return
    fire_cooldown = weapons[weapon_index]["cooldown"]
    ammo -= 1
    _play_tone(shot_sound, 110.0, 0.07, 0.45)
    gun.position.z = -0.72
    var query := PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position + -camera.global_transform.basis.z * 80.0)
    query.exclude = [self]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit and hit.collider.has_method("take_damage"):
        hit.collider.take_damage(weapons[weapon_index]["damage"])
    _update_hud()

func _switch_weapon():
    weapon_index = 1 - weapon_index
    if gun:
        var tween = create_tween()
        tween.tween_property(gun, "position:x", 0.55, 0.08)
        tween.tween_property(gun, "position:x", 0.32, 0.14)
    ammo = weapons[weapon_index]["mag"]
    reserve_ammo = 48
    pickup_message = "EQUIPPED " + weapons[weapon_index]["name"]
    pickup_message_time = 1.5
    _update_hud()

func _reload():
    if reloading or ammo >= 12 or reserve_ammo <= 0:
        return
    reloading = true
    _play_tone(reload_sound, 70.0, 0.16, 0.25)
    await get_tree().create_timer(1.0).timeout
    var needed: int = int(weapons[weapon_index]["mag"]) - ammo
    var loaded: int = min(needed, reserve_ammo)
    ammo += loaded
    reserve_ammo -= loaded
    reloading = false
    _update_hud()

func _build_weapon_model():
    var barrel := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 0.045
    cylinder.bottom_radius = 0.055
    cylinder.height = 0.45
    barrel.mesh = cylinder
    barrel.rotation_degrees.x = 90
    barrel.position = Vector3(0.32, -0.25, -1.0)
    gun.add_child(barrel)
    var sight := MeshInstance3D.new()
    var sight_mesh := BoxMesh.new()
    sight_mesh.size = Vector3(0.04, 0.08, 0.12)
    sight.mesh = sight_mesh
    sight.position = Vector3(0, 0.12, -0.18)
    gun.add_child(sight)

func _play_tone(player: AudioStreamPlayer, frequency: float, duration: float, volume: float):
    player.play()
    var playback = player.get_stream_playback()
    if playback != null and playback.has_method("push_frame"):
        var frames = int(22050.0 * duration)
        for i in range(frames):
            var fade = 1.0 - float(i) / float(frames)
            var sample = sin(TAU * frequency * float(i) / 22050.0) * volume * fade
            playback.push_frame(Vector2(sample, sample))

func _make_sound(frequency: float, duration: float) -> AudioStreamPlayer:
    var player := AudioStreamPlayer.new()
    var generator := AudioStreamGenerator.new()
    generator.mix_rate = 22050.0
    generator.buffer_length = duration
    player.stream = generator
    add_child(player)
    return player

func take_damage(amount):
    if ended:
        return
    health = max(0, health - amount)
    if health <= 0:
        _finish("YOU DIED")

func _finish(message: String):
    ended = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    hud.text = message + "\n\n按 F5 重新开始"
    var menu = get_node_or_null("/root/StormZero/Menu")
    if menu and menu.has_method("show_result"):
        menu.show_result(message)
    set_process_input(false)

func _update_hud():
    if not hud or ended:
        return
    if global_position.z < -32: map_area = "SECTOR C: FLOODWAY"
    elif global_position.z < -16: map_area = "SECTOR B: CENTRAL BRIDGE"
    else: map_area = "SECTOR A: OUTER TUNNEL"
    var remaining = get_tree().get_nodes_in_group("enemies").size()
    var objective_text = "OBJECTIVE COMPLETE" if remaining == 0 else objective + " (%d LEFT)" % remaining
    var extra = "\n" + objective_text
    if pickup_message_time > 0.0: extra += "\n" + pickup_message
    if cover_hint != "": extra += "\n" + cover_hint
    hud.text = "STORM ZERO  |  %s\nMAP: %s\nHP %d/100   AMMO %d  RESERVE %d%s\nWASD 移动  鼠标瞄准  左键射击  R 换弹" % [weapons[weapon_index]["name"], map_area, health, ammo, reserve_ammo, extra]

func _save_game():
    var data = {"position": [global_position.x, global_position.y, global_position.z], "health": health, "ammo": ammo, "reserve": reserve_ammo, "weapon": weapon_index}
    var file = FileAccess.open("user://storm_zero_save.json", FileAccess.WRITE)
    file.store_string(JSON.stringify(data))
    pickup_message = "GAME SAVED"
    pickup_message_time = 2.0

func _load_game():
    if not FileAccess.file_exists("user://storm_zero_save.json"):
        pickup_message = "NO SAVE FOUND"
        pickup_message_time = 2.0
        return
    var file = FileAccess.open("user://storm_zero_save.json", FileAccess.READ)
    var data = JSON.parse_string(file.get_as_text())
    if data:
        var pos = data.get("position", [0, 1.2, 8])
        global_position = Vector3(pos[0], pos[1], pos[2])
        health = data.get("health", 100)
        ammo = data.get("ammo", 12)
        reserve_ammo = data.get("reserve", 48)
        weapon_index = data.get("weapon", 0)
        pickup_message = "GAME LOADED"
        pickup_message_time = 2.0

func _update_navigation():
    if not nav_label: return
    var exit_pos = Vector3(0, 1, -58)
    var to_exit = exit_pos - global_position
    var forward = -global_transform.basis.z
    var side = forward.cross(to_exit.normalized()).y
    var symbol = "↑"
    if abs(side) > 0.25: symbol = "→" if side < 0 else "←"
    nav_label.text = "EXIT " + symbol + "  %dm" % int(to_exit.length())

func reach_exit():
    if get_tree().get_nodes_in_group("enemies").is_empty():
        _finish("MISSION COMPLETE - EXTRACTION")
    else:
        pickup_message = "出口锁定：先消灭所有敌人"
        pickup_message_time = 2.0
