extends Node

var world: Node3D
var ui: CanvasLayer
var selected_time := "День"
var selected_weather := "Снегопад"
var driving := false
var status_label: Label

func _ready() -> void:
	_show_menu()

func _make_button(parent: Control, caption: String, size: Vector2, callback: Callable) -> Button:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size = size
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_color_override("font_color", Color(0.95, 0.98, 1))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_stylebox_override("normal", _panel_style(Color(0.10, 0.22, 0.34, 0.96), 14))
	b.add_theme_stylebox_override("hover", _panel_style(Color(0.16, 0.36, 0.52, 1), 14))
	b.add_theme_stylebox_override("pressed", _panel_style(Color(0.06, 0.15, 0.25, 1), 14))
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func _panel_style(color: Color, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	s.border_width_bottom = 2
	s.border_color = Color(0.45, 0.72, 0.88, 0.65)
	return s

func _base_ui() -> Control:
	if is_instance_valid(ui): ui.queue_free()
	ui = CanvasLayer.new()
	add_child(ui)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(root)
	return root

func _show_menu() -> void:
	if is_instance_valid(world): world.queue_free()
	var root := _base_ui()
	var bg := ColorRect.new()
	bg.color = Color(0.035, 0.075, 0.13, 1)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var title := Label.new()
	title.text = "WINTER CITY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 58)
	title.add_theme_color_override("font_color", Color(0.84, 0.94, 1))
	title.position = Vector2(0, 75)
	title.size = Vector2(1280, 85)
	root.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "СИМУЛЯТОР УБОРКИ СНЕГА"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color(0.55, 0.78, 0.91))
	subtitle.position = Vector2(0, 155)
	subtitle.size = Vector2(1280, 35)
	root.add_child(subtitle)
	var menu := VBoxContainer.new()
	menu.position = Vector2(440, 265)
	menu.size = Vector2(400, 280)
	menu.add_theme_constant_override("separation", 18)
	root.add_child(menu)
	_make_button(menu, "ИГРАТЬ", Vector2(400, 68), _show_setup)
	_make_button(menu, "НАСТРОЙКИ", Vector2(400, 58), _show_settings)
	var version := Label.new()
	version.text = "EARLY PROTOTYPE • 0.2"
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.position = Vector2(0, 665)
	version.size = Vector2(1280, 30)
	version.add_theme_color_override("font_color", Color(0.42, 0.56, 0.67))
	root.add_child(version)

func _show_settings() -> void:
	var root := _base_ui()
	var title := Label.new()
	title.text = "НАСТРОЙКИ"
	title.position = Vector2(0, 85)
	title.size = Vector2(1280, 70)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	root.add_child(title)
	var info := Label.new()
	info.text = "Графика: стандартная\nУправление: сенсорные кнопки / WASD на ПК\nЗвук: настройки звука будут добавлены позже"
	info.position = Vector2(330, 250)
	info.size = Vector2(620, 160)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 22)
	root.add_child(info)
	_make_button(root, "НАЗАД", Vector2(250, 58), _show_menu).position = Vector2(515, 520)

func _show_setup() -> void:
	var root := _base_ui()
	var title := Label.new()
	title.text = "НОВАЯ СМЕНА"
	title.position = Vector2(0, 45)
	title.size = Vector2(1280, 70)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	root.add_child(title)
	var time_label := Label.new()
	time_label.text = "ВРЕМЯ СУТОК"
	time_label.position = Vector2(250, 175)
	time_label.size = Vector2(300, 40)
	time_label.add_theme_font_size_override("font_size", 24)
	root.add_child(time_label)
	var times := HBoxContainer.new()
	times.position = Vector2(250, 225)
	times.size = Vector2(780, 60)
	times.add_theme_constant_override("separation", 12)
	root.add_child(times)
	for t in ["Утро", "День", "Вечер", "Ночь"]:
		_make_button(times, t, Vector2(180, 55), func(): selected_time = t; _show_setup())
	var weather_label := Label.new()
	weather_label.text = "ПОГОДА"
	weather_label.position = Vector2(250, 340)
	weather_label.size = Vector2(300, 40)
	weather_label.add_theme_font_size_override("font_size", 24)
	root.add_child(weather_label)
	var weathers := HBoxContainer.new()
	weathers.position = Vector2(250, 390)
	weathers.size = Vector2(780, 60)
	weathers.add_theme_constant_override("separation", 12)
	root.add_child(weathers)
	for w in ["Ясно", "Ветер", "Снегопад"]:
		_make_button(weathers, w, Vector2(245, 55), func(): selected_weather = w; _show_setup())
	var chosen := Label.new()
	chosen.text = "Выбрано: %s • %s" % [selected_time, selected_weather]
	chosen.position = Vector2(0, 475)
	chosen.size = Vector2(1280, 35)
	chosen.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chosen.add_theme_font_size_override("font_size", 20)
	root.add_child(chosen)
	_make_button(root, "НАЧАТЬ РАБОТУ", Vector2(330, 65), _start_game).position = Vector2(475, 535)
	_make_button(root, "НАЗАД", Vector2(180, 48), _show_menu).position = Vector2(550, 615)

func _start_game() -> void:
	if is_instance_valid(ui): ui.queue_free()
	world = Node3D.new()
	world.set_script(load("res://scripts/world.gd"))
	world.time_of_day = selected_time
	world.weather = selected_weather
	add_child(world)
	_build_hud()

func _build_hud() -> void:
	var root := _base_ui()
	var top := Panel.new()
	top.position = Vector2(18, 15)
	top.size = Vector2(420, 78)
	top.add_theme_stylebox_override("panel", _panel_style(Color(0.04, 0.12, 0.20, 0.88), 12))
	root.add_child(top)
	status_label = Label.new()
	status_label.text = "Смена: %s • %s\nСоберите снег и очистите улицу" % [selected_time, selected_weather]
	status_label.position = Vector2(15, 10)
	status_label.size = Vector2(390, 58)
	status_label.add_theme_font_size_override("font_size", 17)
	top.add_child(status_label)
	var exit_btn := _make_button(root, "МЕНЮ", Vector2(120, 48), _show_menu)
	exit_btn.position = Vector2(1135, 18)
	var controls := [ ["◀", "turn_left"], ["▲", "move_forward"], ["▼", "move_backward"], ["▶", "turn_right"] ]
	for i in range(controls.size()):
		var b := Button.new()
		b.text = controls[i][0]
		b.position = Vector2(35 + i * 92, 590)
		b.size = Vector2(78, 78)
		b.add_theme_font_size_override("font_size", 30)
		b.add_theme_stylebox_override("normal", _panel_style(Color(0.08, 0.20, 0.30, 0.9), 18))
		var action: String = controls[i][1]
		b.button_down.connect(func(): Input.action_press(action))
		b.button_up.connect(func(): Input.action_release(action))
		root.add_child(b)
	var shovel := _make_button(root, "ЛОПАТА", Vector2(145, 55), func(): _show_message("Лопата будет доступна в следующем обновлении"))
	shovel.position = Vector2(1090, 600)

func _show_message(message: String) -> void:
	if is_instance_valid(status_label): status_label.text = message
