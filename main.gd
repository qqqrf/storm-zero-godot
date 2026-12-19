extends Node3D

var player_pos := Vector3(0, 1.8, 6)
var yaw := 0.0
var pitch := 0.0
var speed := 6.0

func _ready():
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    queue_redraw()

func _unhandled_input(event):
    if event is InputEventMouseMotion:
        yaw -= event.relative.x * 0.002
        pitch = clamp(pitch - event.relative.y * 0.002, -1.4, 1.4)
    if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta):
    var direction := Vector3.ZERO
    if Input.is_key_pressed(KEY_W): direction.z -= 1
    if Input.is_key_pressed(KEY_S): direction.z += 1
    if Input.is_key_pressed(KEY_A): direction.x -= 1
    if Input.is_key_pressed(KEY_D): direction.x += 1
    if direction.length() > 0:
        player_pos += direction.normalized() * speed * delta
    queue_redraw()

func _draw():
    draw_rect(Rect2(0, 0, 1280, 720), Color("#07131f"))
    for y in range(350, 720, 35):
        draw_line(Vector2(0, y), Vector2(1280, y), Color("#12354a"), 1)
    for x in range(0, 1280, 80):
        draw_line(Vector2(640, 350), Vector2(x, 720), Color("#12354a"), 1)
    draw_string(ThemeDB.fallback_font, Vector2(40, 60), "STORM ZERO", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("#ff6b2c"))
    draw_string(ThemeDB.fallback_font, Vector2(40, 95), "GODOT 4 FPS PROTOTYPE", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#9ec7d8"))
    draw_string(ThemeDB.fallback_font, Vector2(40, 680), "WASD 移动   鼠标视角   ESC 释放鼠标", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
    draw_line(Vector2(630, 350), Vector2(650, 350), Color.WHITE, 2)
    draw_line(Vector2(640, 340), Vector2(640, 360), Color.WHITE, 2)
