extends "res://scripts/header_style.gd"

signal main_menu_requested

const POPUP_PANEL_RECT := Rect2(70.0, 210.0, 580.0, 680.0)
const POPUP_BUTTON_SIZE := Vector2(420.0, 78.0)
const POPUP_BUTTON_X := 150.0
const POPUP_BUTTON_START_Y := 330.0
const POPUP_BUTTON_STEP := 96.0
const POPUP_PRESSED_OFFSET := Vector2(0.0, 4.0)
const POPUP_DIM_ALPHA := 0.62

const PAUSE_BUTTON_RESUME := "resume"
const PAUSE_BUTTON_MAIN_MENU := "main_menu"
const PAUSE_BUTTON_RESTART := "restart"
const PAUSE_BUTTON_SETTINGS := "settings"
const PAUSE_BUTTON_HOW_TO_PLAY := "how_to_play"

const SETTINGS_POPUP_RECT := Rect2(70.0, 250.0, 580.0, 700.0)
const TITLE_PLAY_RECT := Rect2(110.0, 620.0, 500.0, 84.0)
const TITLE_MISSIONS_RECT := Rect2(110.0, 724.0, 500.0, 84.0)
const TITLE_ENDLESS_RECT := Rect2(110.0, 828.0, 500.0, 84.0)
const TITLE_SOUND_RECT := Rect2(268.0, 980.0, 72.0, 72.0)
const TITLE_SETTINGS_RECT := Rect2(380.0, 980.0, 72.0, 72.0)

var pause_button_press_candidate := ""
var pause_button_pressed_visual := ""
var title_screen_open := false
var title_settings_open := false
var title_pressed_button := ""
var opened_missions_from_title := false


func _ready() -> void:
	super._ready()
	title_screen_open = _should_open_title_screen()
	if not main_menu_requested.is_connected(_on_main_menu_requested):
		main_menu_requested.connect(_on_main_menu_requested)


func _should_open_title_screen() -> bool:
	return true


func _on_main_menu_requested() -> void:
	menu_open = false
	menu_page = 0
	title_screen_open = true
	title_settings_open = false
	queue_redraw()


func _popup_button_rect(button_index: int) -> Rect2:
	return Rect2(
		Vector2(POPUP_BUTTON_X, POPUP_BUTTON_START_Y + POPUP_BUTTON_STEP * float(button_index)),
		POPUP_BUTTON_SIZE
	)


func _popup_resume_rect() -> Rect2:
	return _popup_button_rect(0)


func _popup_main_menu_rect() -> Rect2:
	return _popup_button_rect(1)


func _popup_restart_rect() -> Rect2:
	return _popup_button_rect(2)


func _popup_settings_rect() -> Rect2:
	return _popup_button_rect(3)


func _popup_how_to_play_rect() -> Rect2:
	return _popup_button_rect(4)


func _settings_backgrounds_rect() -> Rect2:
	return Rect2(145.0, 400.0, 430.0, 68.0)


func _settings_ball_sounds_rect() -> Rect2:
	return Rect2(145.0, 484.0, 430.0, 68.0)


func _settings_speed_rect() -> Rect2:
	return Rect2(145.0, 568.0, 430.0, 68.0)


func _settings_back_rect() -> Rect2:
	return Rect2(235.0, 820.0, 250.0, 64.0)


func _draw() -> void:
	_update_responsive_layout()
	_set_draw_offset(Vector2.ZERO)
	var full_area := Rect2(Vector2.ZERO, layout_viewport_size)
	_draw_fullscreen_background(full_area)

	if title_screen_open:
		_set_draw_offset(Vector2(layout_content_x, layout_menu_y_offset))
		if title_settings_open or menu_open:
			if menu_page == 0 and title_settings_open:
				_draw_settings_popup()
			else:
				_draw_menu_overlay()
		else:
			_draw_title_screen()
		_set_draw_offset(Vector2.ZERO)
		return

	_set_draw_offset(Vector2(layout_content_x, layout_header_y_offset))
	_draw_header()

	_set_draw_offset(Vector2(layout_content_x, layout_board_y_offset))
	_draw_playfield()
	_draw_launch_line()
	_draw_blocks()
	_draw_pickups()
	_draw_ion_powers()
	_draw_ghost_cores()
	_draw_supernova_cores()
	_draw_ion_beam_effects()
	_draw_supernova_effects()

	if state == TurnState.AIMING:
		_draw_launcher()
		if is_aiming:
			_draw_aim_guide()

	_draw_active_balls()

	_set_draw_offset(Vector2(layout_content_x, layout_footer_y_offset))
	_draw_footer()

	_set_draw_offset(Vector2(layout_content_x, layout_board_y_offset))
	if state == TurnState.GAME_OVER:
		_draw_game_over()

	if menu_open:
		_set_draw_offset(Vector2.ZERO)
		draw_rect(full_area, Color(RykoFlatSpaceUi.BG, POPUP_DIM_ALPHA), true)
		_set_draw_offset(Vector2(layout_content_x, layout_menu_y_offset))
		var launcher := get_node_or_null("LevelLauncherAccess")
		var missions_overlay_open := launcher != null and bool(launcher.get("overlay_open"))
		if not missions_overlay_open:
			_draw_menu_overlay()

	_set_draw_offset(Vector2.ZERO)


func _draw_title_screen() -> void:
	RykoFlatSpaceUi.draw_logo(self, score_font, Vector2(W * 0.5, 280.0))
	_draw_title_button(TITLE_PLAY_RECT, "PLAY", RykoFlatSpaceUi.CORAL, RykoFlatSpaceUi.CORAL_DEPTH, "play")
	_draw_title_button(TITLE_MISSIONS_RECT, "MISSIONS", RykoFlatSpaceUi.PANEL_SOFT, RykoFlatSpaceUi.PANEL_DEEP, "missions")
	_draw_title_button(TITLE_ENDLESS_RECT, "ENDLESS", RykoFlatSpaceUi.PANEL_SOFT, RykoFlatSpaceUi.PANEL_DEEP, "endless")

	var music_on := bool(ProjectSettings.get_setting("ryko/background_music_enabled", true))
	RykoFlatSpaceUi.draw_round_rect(self, Rect2(TITLE_SOUND_RECT.position + Vector2(0.0, 5.0), TITLE_SOUND_RECT.size), RykoFlatSpaceUi.PANEL_DEEP, 36.0)
	RykoFlatSpaceUi.draw_round_rect(self, TITLE_SOUND_RECT, RykoFlatSpaceUi.PAUSE, 36.0)
	RykoFlatSpaceUi.draw_speaker_icon(self, TITLE_SOUND_RECT.get_center(), RykoFlatSpaceUi.CREAM, not music_on)
	RykoFlatSpaceUi.draw_round_rect(self, Rect2(TITLE_SETTINGS_RECT.position + Vector2(0.0, 5.0), TITLE_SETTINGS_RECT.size), RykoFlatSpaceUi.PANEL_DEEP, 36.0)
	RykoFlatSpaceUi.draw_round_rect(self, TITLE_SETTINGS_RECT, RykoFlatSpaceUi.PAUSE, 36.0)
	RykoFlatSpaceUi.draw_gear_icon(self, TITLE_SETTINGS_RECT.get_center(), RykoFlatSpaceUi.CREAM)
	RykoFlatSpaceUi.draw_label(self, hud_font, "BEST  %s" % _format_score(best_score), Vector2(W * 0.5, 1148.0), 16, Color(RykoFlatSpaceUi.MUTED, 0.95))


func _draw_title_button(rect: Rect2, label: String, fill: Color, depth: Color, button_id: String) -> void:
	var face := RykoFlatSpaceUi.draw_depth_button(self, rect, fill, depth, 42.0, title_pressed_button == button_id)
	RykoFlatSpaceUi.draw_label(self, round_font, label, face.get_center(), 26, RykoFlatSpaceUi.CREAM)


func _draw_menu_overlay() -> void:
	if menu_page == 0:
		_draw_pause_popup()
		return
	if menu_page == 4:
		_draw_settings_popup()
		return
	super._draw_menu_overlay()


func _draw_pause_popup() -> void:
	RykoFlatSpaceUi.draw_round_rect(self, POPUP_PANEL_RECT, Color(RykoFlatSpaceUi.PANEL, 0.98), 32.0)
	RykoFlatSpaceUi.draw_label(self, score_font, "PAUSED", Vector2(W * 0.5, 270.0), 32, RykoFlatSpaceUi.CREAM)
	_draw_pause_button(_popup_resume_rect(), "RESUME", RykoFlatSpaceUi.GOLD, PAUSE_BUTTON_RESUME)
	_draw_pause_button(_popup_main_menu_rect(), "MAIN MENU", RykoFlatSpaceUi.PANEL_SOFT, PAUSE_BUTTON_MAIN_MENU)
	_draw_pause_button(_popup_restart_rect(), "RESTART", RykoFlatSpaceUi.CORAL, PAUSE_BUTTON_RESTART)
	_draw_pause_button(_popup_settings_rect(), "SETTINGS", RykoFlatSpaceUi.PANEL_SOFT, PAUSE_BUTTON_SETTINGS)
	_draw_pause_button(_popup_how_to_play_rect(), "HOW TO PLAY", RykoFlatSpaceUi.PANEL_SOFT, PAUSE_BUTTON_HOW_TO_PLAY)


func _draw_pause_button(button_rect: Rect2, label: String, fill: Color, button_id: String) -> void:
	var pressed := pause_button_pressed_visual == button_id
	var depth := fill.darkened(0.22)
	var face := RykoFlatSpaceUi.draw_depth_button(self, button_rect, fill, depth, 28.0, pressed)
	var label_color := RykoFlatSpaceUi.BG if fill == RykoFlatSpaceUi.GOLD else RykoFlatSpaceUi.CREAM
	RykoFlatSpaceUi.draw_label(self, round_font, label, face.get_center(), 22, label_color)


func _draw_settings_popup() -> void:
	RykoFlatSpaceUi.draw_round_rect(self, SETTINGS_POPUP_RECT, Color(RykoFlatSpaceUi.PANEL, 0.98), 32.0)
	RykoFlatSpaceUi.draw_label(self, score_font, "SETTINGS", Vector2(W * 0.5, 310.0), 30, RykoFlatSpaceUi.CREAM)
	_draw_menu_action_button(_settings_backgrounds_rect(), "BACKGROUNDS", RykoFlatSpaceUi.PANEL_SOFT)
	_draw_menu_action_button(_settings_ball_sounds_rect(), "BALL SOUNDS", RykoFlatSpaceUi.PANEL_SOFT)
	_draw_menu_action_button(_settings_speed_rect(), "SPEED  %s" % BALL_SPEED_LABELS[selected_ball_speed], RykoFlatSpaceUi.PANEL_SOFT)
	_draw_menu_action_button(_settings_back_rect(), "BACK", RykoFlatSpaceUi.INDIGO)


func _pause_button_at_point(pointer: Vector2) -> String:
	if _popup_resume_rect().has_point(pointer):
		return PAUSE_BUTTON_RESUME
	if _popup_main_menu_rect().has_point(pointer):
		return PAUSE_BUTTON_MAIN_MENU
	if _popup_restart_rect().has_point(pointer):
		return PAUSE_BUTTON_RESTART
	if _popup_settings_rect().has_point(pointer):
		return PAUSE_BUTTON_SETTINGS
	if _popup_how_to_play_rect().has_point(pointer):
		return PAUSE_BUTTON_HOW_TO_PLAY
	return ""


func _pause_button_rect(button_id: String) -> Rect2:
	match button_id:
		PAUSE_BUTTON_RESUME:
			return _popup_resume_rect()
		PAUSE_BUTTON_MAIN_MENU:
			return _popup_main_menu_rect()
		PAUSE_BUTTON_RESTART:
			return _popup_restart_rect()
		PAUSE_BUTTON_SETTINGS:
			return _popup_settings_rect()
		PAUSE_BUTTON_HOW_TO_PLAY:
			return _popup_how_to_play_rect()
	return Rect2()


func _begin_pause_button_press(pointer: Vector2) -> void:
	pause_button_press_candidate = _pause_button_at_point(pointer)
	pause_button_pressed_visual = pause_button_press_candidate
	queue_redraw()


func _update_pause_button_press(pointer: Vector2) -> void:
	if pause_button_press_candidate.is_empty():
		return
	var should_look_pressed := _pause_button_rect(pause_button_press_candidate).has_point(pointer)
	var next_visual := pause_button_press_candidate if should_look_pressed else ""
	if next_visual == pause_button_pressed_visual:
		return
	pause_button_pressed_visual = next_visual
	queue_redraw()


func _finish_pause_button_press(pointer: Vector2) -> void:
	var activated_button := ""
	if not pause_button_press_candidate.is_empty() and _pause_button_rect(pause_button_press_candidate).has_point(pointer):
		activated_button = pause_button_press_candidate
	pause_button_press_candidate = ""
	pause_button_pressed_visual = ""
	queue_redraw()
	if not activated_button.is_empty():
		_activate_pause_button(activated_button)


func _cancel_pause_button_press() -> void:
	if pause_button_press_candidate.is_empty() and pause_button_pressed_visual.is_empty():
		return
	pause_button_press_candidate = ""
	pause_button_pressed_visual = ""
	queue_redraw()


func _activate_pause_button(button_id: String) -> void:
	match button_id:
		PAUSE_BUTTON_RESUME:
			menu_open = false
			queue_redraw()
		PAUSE_BUTTON_MAIN_MENU:
			main_menu_requested.emit()
		PAUSE_BUTTON_RESTART:
			menu_open = false
			_start_new_run()
		PAUSE_BUTTON_SETTINGS:
			menu_page = 4
			queue_redraw()
		PAUSE_BUTTON_HOW_TO_PLAY:
			menu_page = 1
			queue_redraw()


func _handle_pause_menu_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var pointer := _screen_to_menu(event.position)
		if event.pressed:
			_begin_pause_button_press(pointer)
		else:
			_finish_pause_button_press(pointer)
		return

	if event is InputEventScreenDrag:
		_update_pause_button_press(_screen_to_menu(event.position))
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var pointer := _screen_to_menu(event.position)
		if event.pressed:
			_begin_pause_button_press(pointer)
		else:
			_finish_pause_button_press(pointer)
		return

	if event is InputEventMouseMotion and not pause_button_press_candidate.is_empty():
		_update_pause_button_press(_screen_to_menu(event.position))


func _title_button_at_point(pointer: Vector2) -> String:
	if TITLE_PLAY_RECT.has_point(pointer):
		return "play"
	if TITLE_MISSIONS_RECT.has_point(pointer):
		return "missions"
	if TITLE_ENDLESS_RECT.has_point(pointer):
		return "endless"
	if TITLE_SOUND_RECT.has_point(pointer):
		return "sound"
	if TITLE_SETTINGS_RECT.has_point(pointer):
		return "settings"
	return ""


func _toggle_title_music() -> void:
	var enabled := bool(ProjectSettings.get_setting("ryko/background_music_enabled", true))
	ProjectSettings.set_setting("ryko/background_music_enabled", not enabled)
	var bus_index := AudioServer.get_bus_index("RYKO_MUSIC")
	if bus_index < 0:
		AudioServer.add_bus()
		bus_index = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus_index, "RYKO_MUSIC")
	for player in music_players:
		if is_instance_valid(player):
			player.bus = "RYKO_MUSIC"
	AudioServer.set_bus_mute(bus_index, enabled)
	queue_redraw()


func _open_title_missions() -> void:
	title_screen_open = false
	title_settings_open = false
	opened_missions_from_title = true
	menu_open = true
	menu_page = 4
	var launcher := get_node_or_null("LevelLauncherAccess")
	if launcher != null:
		launcher.set("overlay_open", true)
		if launcher.has_method("_refresh_catalog"):
			launcher.call("_refresh_catalog")
	queue_redraw()


func _handle_title_press(pointer: Vector2) -> void:
	if title_settings_open:
		_handle_menu_press(pointer)
		return
	var button_id := _title_button_at_point(pointer)
	title_pressed_button = button_id
	queue_redraw()
	match button_id:
		"play":
			title_screen_open = false
			if state == TurnState.GAME_OVER:
				_start_new_run()
			queue_redraw()
		"endless":
			title_screen_open = false
			_start_new_run()
		"missions":
			_open_title_missions()
		"sound":
			_toggle_title_music()
		"settings":
			title_settings_open = true
			menu_open = true
			menu_page = 4
			queue_redraw()
	title_pressed_button = ""


func _unhandled_input(event: InputEvent) -> void:
	if title_screen_open:
		var pressed_position := Vector2(-1.0, -1.0)
		if event is InputEventScreenTouch and event.pressed:
			pressed_position = event.position
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			pressed_position = event.position
		if pressed_position.x >= 0.0:
			if title_settings_open or menu_open:
				_handle_menu_press(_screen_to_menu(pressed_position))
			else:
				_handle_title_press(_screen_to_menu(pressed_position))
		return

	if menu_open and menu_page == 0:
		_handle_pause_menu_input(event)
		return
	_cancel_pause_button_press()
	super._unhandled_input(event)


func _handle_menu_press(pointer: Vector2) -> void:
	if menu_page == 0:
		var button_id := _pause_button_at_point(pointer)
		if not button_id.is_empty():
			_activate_pause_button(button_id)
		return

	if menu_page == 4:
		if _settings_backgrounds_rect().has_point(pointer):
			menu_page = 2
			menu_open = true
			title_settings_open = false
			queue_redraw()
			return
		if _settings_ball_sounds_rect().has_point(pointer):
			menu_page = 3
			menu_open = true
			title_settings_open = false
			queue_redraw()
			return
		if _settings_speed_rect().has_point(pointer):
			_select_ball_speed((selected_ball_speed + 1) % BALL_SPEED_MULTIPLIERS.size(), true)
			queue_redraw()
			return
		if _settings_back_rect().has_point(pointer):
			if title_screen_open:
				title_settings_open = false
				menu_open = false
				menu_page = 0
			else:
				menu_page = 0
			queue_redraw()
			return
		return

	super._handle_menu_press(pointer)
	if title_screen_open and menu_page == 0:
		title_settings_open = true
		menu_page = 4
		menu_open = true
		queue_redraw()
