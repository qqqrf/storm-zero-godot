extends Node2D

var player := Vector2(640, 360)
var enemies := [Vector2(260, 220), Vector2(980, 260), Vector2(820, 560)]
var bullets: Array[Dictionary] = []
var hp := 100
var ammo := 12
var message := "按 WASD 移动，鼠标左键射击"

func _ready():
    queue_redraw()

func _process(delta):
    var move := Vector2.ZERO
    if Input.is_key_pressed(KEY_W): move.y -= 1
    if Input.is_key_pressed(KEY_S): move.y += 1
    if Input.is_key_pressed(KEY_A): move.x -= 1
    if Input.is_key_pressed(KEY_D): move.x += 1
    if move.length() > 0:
        player += move.normalized() * 260.0 * delta
        player.x = clamp(player.x, 40.0, 1240.0)
        player.y = clamp(player.y, 80.0, 680.0)
    for bullet in bullets:
        bullet.position += bullet.velocity * delta
    bullets = bullets.filter(func(b): return b.position.x > 0 and b.position.x < 1280 and b.position.y > 0 and b.position.y < 720)
    for i in range(enemies.size() - 1, -1, -1):
        var enemy = enemies[i]
        for bullet in bullets:
            if enemy.distance_to(bullet.position) < 28:
                enemies.remove_at(i)
                break
    queue_redraw()

func _input(event):
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and ammo > 0:
        var direction = (event.position - player).normalized()
        bullets.append({"position": player, "velocity": direction * 700.0})
        ammo -= 1
    if event is InputEventKey and event.pressed and event.keycode == KEY_R:
        ammo = 12
        message = "已换弹"

func _draw():
    draw_rect(Rect2(0, 0, 1280, 720), Color("#07131f"))
    for y in range(100, 720, 50):
        draw_line(Vector2(0, y), Vector2(1280, y), Color("#12354a"), 1)
    draw_string(ThemeDB.fallback_font, Vector2(36, 48), "STORM ZERO: RAIN DISTRICT", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#ff7040"))
    draw_string(ThemeDB.fallback_font, Vector2(36, 78), "MINIMAL RUNNABLE PROTOTYPE", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#8ed8e8"))
    draw_string(ThemeDB.fallback_font, Vector2(36, 700), message + "   HP %d   AMMO %d   ENEMIES %d" % [hp, ammo, enemies.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
    draw_circle(player, 18, Color("#62d6ff"))
    draw_circle(player, 8, Color("#eaf7ff"))
    for enemy in enemies:
        draw_circle(enemy, 20, Color("#ff4355"))
        draw_circle(enemy, 8, Color("#ffd34e"))
    for bullet in bullets:
        draw_circle(bullet.position, 4, Color("#fff0a0"))
