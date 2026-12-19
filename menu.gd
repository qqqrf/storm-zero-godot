extends CanvasLayer

var start_panel: ColorRect
var pause_panel: ColorRect
var result_panel: ColorRect

func _ready():
    process_mode = Node.PROCESS_MODE_ALWAYS
    start_panel = _make_panel("STORM ZERO\n\nRAIN DISTRICT", "开始任务")
    pause_panel = _make_panel("PAUSED", "继续游戏")
    pause_panel.visible = false
    result_panel = _make_panel("MISSION RESULT", "重新开始")
    result_panel.visible = false
    get_tree().paused = true
    var start_button = start_panel.get_node("Button")
    start_button.pressed.connect(_start)
    var result_button = result_panel.get_node("Button")
    result_button.pressed.connect(_restart)
    var pause_button = pause_panel.get_node("Button")
    pause_button.pressed.connect(_resume)

func _make_panel(title: String, button_text: String) -> ColorRect:
    var panel := ColorRect.new()
    panel.color = Color(0.02, 0.06, 0.1, 0.94)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(panel)
    var label := Label.new()
    label.text = title
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.position = Vector2(0, 170)
    label.size = Vector2(1280, 140)
    label.add_theme_font_size_override("font_size", 42)
    panel.add_child(label)
    var button := Button.new()
    button.name = "Button"
    button.text = button_text
    button.position = Vector2(510, 370)
    button.size = Vector2(260, 64)
    button.add_theme_font_size_override("font_size", 24)
    panel.add_child(button)
    var hint := Label.new()
    hint.text = "WASD 移动  |  鼠标瞄准  |  左键射击  |  R 换弹  |  ESC 暂停"
    hint.position = Vector2(0, 500)
    hint.size = Vector2(1280, 40)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    panel.add_child(hint)
    return panel

func _start():
    start_panel.visible = false
    get_tree().paused = false
    process_mode = Node.PROCESS_MODE_ALWAYS
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func toggle_pause():
    if not start_panel.visible:
        pause_panel.visible = not pause_panel.visible
        get_tree().paused = pause_panel.visible
        if pause_panel.visible:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _resume():
    pause_panel.visible = false
    get_tree().paused = false
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func show_result(message: String):
    result_panel.get_node("Label").text = message
    result_panel.visible = true
    get_tree().paused = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _restart():
    get_tree().paused = false
    get_tree().reload_current_scene()
