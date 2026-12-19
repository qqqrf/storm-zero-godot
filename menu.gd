extends CanvasLayer

var start_panel: ColorRect
var pause_panel: ColorRect
var result_panel: ColorRect
var settings_panel: ColorRect
var volume := 0.0

func _ready():
    process_mode = Node.PROCESS_MODE_ALWAYS
    start_panel = _make_panel("STORM ZERO\n\nRAIN DISTRICT", "开始任务")
    pause_panel = _make_panel("PAUSED", "继续游戏")
    pause_panel.visible = false
    result_panel = _make_panel("MISSION RESULT", "重新开始")
    result_panel.visible = false
    settings_panel = _make_settings_panel()
    settings_panel.visible = false
    get_tree().paused = true
    var settings_button = Button.new()
    settings_button.text = "设置"
    settings_button.position = Vector2(510, 445)
    settings_button.size = Vector2(260, 54)
    start_panel.add_child(settings_button)
    settings_button.pressed.connect(func(): settings_panel.visible = true; start_panel.visible = false)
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

func _make_settings_panel() -> ColorRect:
    var panel = ColorRect.new()
    panel.color = Color(0.02, 0.06, 0.1, 0.97)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(panel)
    var title = Label.new()
    title.text = "SETTINGS"
    title.position = Vector2(0, 120)
    title.size = Vector2(1280, 60)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 36)
    panel.add_child(title)
    var volume_button = Button.new()
    volume_button.text = "音量：%d%%" % int((volume + 1.0) * 50.0)
    volume_button.position = Vector2(470, 260)
    volume_button.size = Vector2(340, 54)
    panel.add_child(volume_button)
    volume_button.pressed.connect(func():
        volume = -1.0 if volume >= 0.0 else 0.0
        AudioServer.set_bus_volume_db(0, volume)
        volume_button.text = "音量：%d%%" % int((volume + 1.0) * 50.0))
    var quality = Button.new()
    quality.text = "画质：高（点击切换低）"
    quality.position = Vector2(470, 330)
    quality.size = Vector2(340, 54)
    panel.add_child(quality)
    quality.pressed.connect(func():
        quality.text = "画质：低（点击切换高）" if quality.text.begins_with("画质：高") else "画质：高（点击切换低）")
        get_viewport().scaling_3d_scale = 0.75 if quality.text.begins_with("画质：低") else 1.0)
    var keys = Label.new()
    keys.text = "键位设置\nWASD  移动\n鼠标  视角\n左键  射击\nQ  切换武器\nR  换弹\nF5  重启\nF6/F7  存档/读档"
    keys.position = Vector2(530, 420)
    keys.add_theme_font_size_override("font_size", 20)
    panel.add_child(keys)
    var back = Button.new()
    back.text = "返回"
    back.position = Vector2(540, 610)
    back.size = Vector2(200, 50)
    panel.add_child(back)
    back.pressed.connect(func(): settings_panel.visible = false)
    return panel
