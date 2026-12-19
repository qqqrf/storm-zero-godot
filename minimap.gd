extends Control

var player: Node3D

func _ready():
    custom_minimum_size = Vector2(200, 160)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    queue_redraw()

func _process(_delta):
    queue_redraw()

func _draw():
    draw_rect(Rect2(0, 0, 200, 160), Color(0.02, 0.08, 0.12, 0.88), true)
    draw_rect(Rect2(0, 0, 200, 160), Color("#4e9ab2"), false, 2)
    # 简化关卡墙体与房间轮廓
    var walls = [Rect2(20, 25, 160, 4), Rect2(20, 130, 160, 4), Rect2(20, 25, 4, 109), Rect2(176, 25, 4, 109), Rect2(65, 25, 4, 45), Rect2(130, 90, 4, 44), Rect2(20, 70, 45, 4), Rect2(135, 70, 45, 4)]
    for wall in walls: draw_rect(wall, Color("#6d8790"), true)
    if not is_instance_valid(player): return
    var center = Vector2(100, 80)
    draw_circle(center, 5, Color("#66e0ff"))
    var enemies = get_tree().get_nodes_in_group("enemies")
    for enemy in enemies:
        var offset = Vector2(enemy.global_position.x - player.global_position.x, enemy.global_position.z - player.global_position.z) * 3.0
        offset = offset.limit_length(65.0)
        draw_circle(center + Vector2(offset.x, offset.y), 4, Color("#ff4c5d"))
    var exit_offset = Vector2(-player.global_position.x, -58.0 - player.global_position.z) * 3.0
    draw_circle(center + exit_offset.limit_length(65.0), 5, Color("#ffd34e"))
    draw_string(ThemeDB.fallback_font, Vector2(8, 18), "MAP", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
