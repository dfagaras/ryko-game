extends Node2D

const LevelDefinition = preload("res://scripts/level_definition.gd")

const LEVELS_DIR := "res://levels"
const USER_LEVELS_DIR := "user://levels"
const TEST_SCENE := "res://scenes/level_test.tscn"
const RUNTIME_LEVEL_KEY := "ryko/runtime_test_level_path"
const BACKGROUND_MUSIC_KEY := "ryko/background_music_enabled"
const MUSIC_BUS_NAME := "RYKO_MUSIC"
const W := 720.0

const PANEL := Color("#1D2027")
const PLAYFIELD_BG := Color("#252932")
const CREAM := Color("#F0ECE3")
const AQUA := Color("#C4C9D2")
const CORAL := Color("#E86155")
const AMBER := Color("#F0ECE3")
const MUTED := Color("#878E9C")

# Keep the extra Settings controls in the free space between SPEED and BACK.
const MUSIC_BUTTON_RECT := Rect2(145.0, 736.0, 205.0, 52.0)
const LEVELS_BUTTON_RECT := Rect2(370.0, 736.0, 205.0, 52.0)
const LEVELS_PANEL_RECT := Rect2(70.0, 250.0, 580.0, 720.0)
const LEVELS_BACK_RECT := Rect2(235.0, 855.0, 250.0, 64.0)
const LEVEL_OPTION_HEIGHT := 50.0
const LEVEL_OPTION_GAP := 8.0
const LEVELS_PER_PAGE := 5
const LEVELS_IMPORT_RECT := Rect2(185.0, 710.0, 350.0, 46.0)
const LEVELS_PREV_RECT := Rect2(125.0, 790.0, 150.0, 44.0)
const LEVELS_PAGE_RECT := Rect2(285.0, 790.0, 150.0, 44.0)
const LEVELS_NEXT_RECT := Rect2(445.0, 790.0, 150.0, 44.0)

var overlay_open := false
# Full paths are kept here. Local user:// files override bundled res:// files
# with the same filename so testers can replace a level without rebuilding APK.
var level_files: Array[String] = []
var level_page := 0
var import_status := ""
var fallback_font: Font
var import_pending := false


func _ready() -> void:
	fallback_font = ThemeDB.fallback_font
	_ensure_user_levels_dir()
	_refresh_catalog()
	set_process(true)
	call_deferred("_apply_background_music_state")


func _process(_delta: float) -> void:
	var game := get_parent()
	if game == null:
		return
	if not bool(game.get("menu_open")) or int(game.get("menu_page")) != 4:
		overlay_open = false
	queue_redraw()


func _draw() -> void:
	var game := get_parent()
	if game == null or not bool(game.get("menu_open")):
		return
	if int(game.get("menu_page")) != 4:
		return

	var offset := Vector2(float(game.get("layout_content_x")), float(game.get("layout_menu_y_offset")))
	draw_set_transform(offset, 0.0, Vector2.ONE)
	if overlay_open:
		_draw_levels_overlay()
	else:
		_draw_action_button(MUSIC_BUTTON_RECT, "MUSIC %s" % ("ON" if _background_music_enabled() else "OFF"), AMBER)
		_draw_action_button(LEVELS_BUTTON_RECT, "LEVELS", CORAL)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _input(event: InputEvent) -> void:
	var game := get_parent()
	if game == null or not bool(game.get("menu_open")) or int(game.get("menu_page")) != 4:
		return

	var pressed := false
	var screen_position := Vector2.ZERO
	if event is InputEventScreenTouch and event.pressed:
		pressed = true
		screen_position = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		pressed = true
		screen_position = event.position
	if not pressed:
		return

	var pointer := screen_position - Vector2(float(game.get("layout_content_x")), float(game.get("layout_menu_y_offset")))
	if not overlay_open:
		if MUSIC_BUTTON_RECT.has_point(pointer):
			_toggle_background_music()
			get_viewport().set_input_as_handled()
			queue_redraw()
			return
		if LEVELS_BUTTON_RECT.has_point(pointer):
			overlay_open = true
			level_page = 0
			import_status = ""
			_refresh_catalog()
			get_viewport().set_input_as_handled()
			queue_redraw()
		return

	var page_start := level_page * LEVELS_PER_PAGE
	var page_count := mini(LEVELS_PER_PAGE, maxi(0, level_files.size() - page_start))
	for slot in range(page_count):
		if _level_option_rect(slot).has_point(pointer):
			_launch_level(level_files[page_start + slot])
			get_viewport().set_input_as_handled()
			return

	if LEVELS_IMPORT_RECT.has_point(pointer):
		_open_import_dialog()
		get_viewport().set_input_as_handled()
		return

	if _page_count() > 1:
		if LEVELS_PREV_RECT.has_point(pointer) and level_page > 0:
			level_page -= 1
			get_viewport().set_input_as_handled()
			queue_redraw()
			return
		if LEVELS_NEXT_RECT.has_point(pointer) and level_page < _page_count() - 1:
			level_page += 1
			get_viewport().set_input_as_handled()
			queue_redraw()
			return

	if LEVELS_BACK_RECT.has_point(pointer):
		overlay_open = false
		if bool(game.get("opened_missions_from_title")):
			game.set("opened_missions_from_title", false)
			game.set("title_screen_open", true)
			game.set("title_settings_open", false)
			game.set("menu_open", false)
			game.set("menu_page", 0)
		get_viewport().set_input_as_handled()
		queue_redraw()
		game.queue_redraw()
		return

	# While the launcher is open, don't let the Settings page underneath react.
	get_viewport().set_input_as_handled()


func _background_music_enabled() -> bool:
	return bool(ProjectSettings.get_setting(BACKGROUND_MUSIC_KEY, true))


func _toggle_background_music() -> void:
	ProjectSettings.set_setting(BACKGROUND_MUSIC_KEY, not _background_music_enabled())
	_apply_background_music_state()


func _ensure_music_bus() -> int:
	var bus_index := AudioServer.get_bus_index(MUSIC_BUS_NAME)
	if bus_index >= 0:
		return bus_index
	AudioServer.add_bus()
	bus_index = AudioServer.bus_count - 1
	AudioServer.set_bus_name(bus_index, MUSIC_BUS_NAME)
	return bus_index


func _apply_background_music_state() -> void:
	var game := get_parent()
	if game == null:
		return
	var bus_index := _ensure_music_bus()
	var enabled := _background_music_enabled()

	# Route only the two playlist players to a dedicated music bus. Ball/block
	# SFX remain on their existing bus, so muting BGM cannot mute gameplay audio.
	for child in game.get_children():
		if child is AudioStreamPlayer and String(child.name).begins_with("MusicPlayer"):
			(child as AudioStreamPlayer).bus = MUSIC_BUS_NAME

	var players_variant: Variant = game.get("music_players")
	if typeof(players_variant) == TYPE_ARRAY:
		for player_variant in players_variant:
			if player_variant is AudioStreamPlayer:
				(player_variant as AudioStreamPlayer).bus = MUSIC_BUS_NAME

	# Muting at AudioServer level cannot be undone by the playlist crossfade code
	# changing individual player volumes. This is the authoritative BGM mute.
	AudioServer.set_bus_mute(bus_index, not enabled)


func _ensure_user_levels_dir() -> void:
	var absolute_path := ProjectSettings.globalize_path(USER_LEVELS_DIR)
	if not DirAccess.dir_exists_absolute(absolute_path):
		var error := DirAccess.make_dir_recursive_absolute(absolute_path)
		if error != OK:
			push_error("RYKO could not create local levels directory: %s" % absolute_path)


func _refresh_catalog() -> void:
	level_files.clear()
	var merged_by_filename: Dictionary = {}

	if DirAccess.dir_exists_absolute(LEVELS_DIR):
		for filename in DirAccess.get_files_at(LEVELS_DIR):
			if filename.to_lower().ends_with(".json"):
				merged_by_filename[filename] = LEVELS_DIR.path_join(filename)

	_ensure_user_levels_dir()
	if DirAccess.dir_exists_absolute(USER_LEVELS_DIR):
		for filename in DirAccess.get_files_at(USER_LEVELS_DIR):
			if filename.to_lower().ends_with(".json"):
				# Local copy wins over bundled copy with the same level filename.
				merged_by_filename[filename] = USER_LEVELS_DIR.path_join(filename)

	var filenames: Array = merged_by_filename.keys()
	filenames.sort()
	for filename_variant in filenames:
		level_files.append(String(merged_by_filename[filename_variant]))
	level_page = clampi(level_page, 0, maxi(0, _page_count() - 1))


func _page_count() -> int:
	if level_files.is_empty():
		return 1
	return int(ceili(float(level_files.size()) / float(LEVELS_PER_PAGE)))


func _launch_level(path: String) -> void:
	ProjectSettings.set_setting(RUNTIME_LEVEL_KEY, path)
	var error := get_tree().change_scene_to_file(TEST_SCENE)
	if error != OK:
		push_error("RYKO level launcher could not open test scene for %s" % path)


func _level_option_rect(index: int) -> Rect2:
	return Rect2(125.0, 410.0 + float(index) * (LEVEL_OPTION_HEIGHT + LEVEL_OPTION_GAP), 470.0, LEVEL_OPTION_HEIGHT)


func _level_display_name(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file != null:
		var json := JSON.new()
		if json.parse(file.get_as_text()) == OK and typeof(json.data) == TYPE_DICTIONARY:
			var level_name := String((json.data as Dictionary).get("name", "")).strip_edges()
			if not level_name.is_empty():
				return level_name.to_upper()
	return path.get_file().trim_suffix(".json").replace("_", " ").to_upper()


func _draw_levels_overlay() -> void:
	RykoFlatSpaceUi.draw_round_rect_border(self, LEVELS_PANEL_RECT, PANEL, Color(MUTED, 0.35), 8.0, 1.4)
	_draw_centered("MISSIONS", Vector2(W * 0.5, 310.0), 27, CREAM)

	if level_files.is_empty():
		_draw_centered("NO JSON LEVELS YET", Vector2(W * 0.5, 510.0), 14, Color(CREAM, 0.68))
		_draw_centered("IMPORT A LEVEL JSON FROM YOUR PHONE", Vector2(W * 0.5, 545.0), 10, Color(MUTED, 0.88))
	else:
		var page_start := level_page * LEVELS_PER_PAGE
		var page_count := mini(LEVELS_PER_PAGE, maxi(0, level_files.size() - page_start))
		for slot in range(page_count):
			var rect := _level_option_rect(slot)
			var path := level_files[page_start + slot]
			var local_level := path.begins_with("user://")
			RykoFlatSpaceUi.draw_round_rect_border(
				self,
				rect,
				PLAYFIELD_BG,
				AQUA if local_level else Color(CREAM, 0.22),
				14.0,
				2.5 if local_level else 1.5
			)
			_draw_centered(_level_display_name(path), rect.get_center(), 14, CREAM)
			if local_level:
				_draw_centered("LOCAL", Vector2(rect.end.x - 42.0, rect.get_center().y), 8, AQUA)

	_draw_action_button(LEVELS_IMPORT_RECT, "IMPORT JSON", CORAL)
	if not import_status.is_empty():
		_draw_centered(import_status, Vector2(W * 0.5, 772.0), 10, AQUA)

	if _page_count() > 1:
		_draw_action_button(LEVELS_PREV_RECT, "PREV", PLAYFIELD_BG if level_page > 0 else MUTED)
		RykoFlatSpaceUi.draw_round_rect(self, LEVELS_PAGE_RECT, PLAYFIELD_BG, 18.0)
		_draw_centered("%d / %d" % [level_page + 1, _page_count()], LEVELS_PAGE_RECT.get_center(), 16, CREAM)
		_draw_action_button(LEVELS_NEXT_RECT, "NEXT", PLAYFIELD_BG if level_page < _page_count() - 1 else MUTED)

	_draw_action_button(LEVELS_BACK_RECT, "BACK", PLAYFIELD_BG)


func _open_import_dialog() -> void:
	if import_pending:
		return
	import_pending = true
	import_status = "SELECT FILE..."
	queue_redraw()
	call_deferred("_show_import_dialog")


func _show_import_dialog() -> void:
	if not import_pending:
		return
	if not DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
		import_pending = false
		import_status = "PICKER UNAVAILABLE"
		queue_redraw()
		return

	# Use DisplayServer directly on Android. Godot 4.4 has a known Android bug
	# where FileDialog's native file_selected signal can fail even though the SAF
	# picker itself works. We deliberately accept all MIME types here because
	# browser-downloaded .json files are often tagged as text/plain or
	# application/octet-stream by Android providers; the Ryko parser validates
	# the actual contents after selection.
	var filters := PackedStringArray(["*.*;All files;*/*"])
	var error := DisplayServer.file_dialog_show(
		"Import Ryko Level",
		"",
		"",
		false,
		DisplayServer.FILE_DIALOG_MODE_OPEN_FILE,
		filters,
		Callable(self, "_on_native_import_dialog_result")
	)
	if error != OK:
		import_pending = false
		import_status = "PICKER ERROR %d" % int(error)
		push_error("RYKO native import picker failed to open: %d" % int(error))
		queue_redraw()


func _on_native_import_dialog_result(status: bool, selected_paths: PackedStringArray, _selected_filter_index: int) -> void:
	import_pending = false
	if not status:
		import_status = "IMPORT CANCELED"
		queue_redraw()
		return
	if selected_paths.is_empty():
		import_status = "NO FILE SELECTED"
		queue_redraw()
		return

	var source_path := selected_paths[0]
	# SAF returns content:// URIs on Android. Keep the grant when the runtime
	# exposes the helper; immediate import still works without persistable access.
	if OS.get_name() == "Android" and source_path.begins_with("content://"):
		var android_runtime := Engine.get_singleton("AndroidRuntime")
		if android_runtime != null and android_runtime.has_method("updatePersistableUriPermission"):
			android_runtime.updatePersistableUriPermission(source_path, true)
	_on_import_file_selected(source_path)


func _on_import_file_selected(source_path: String) -> void:
	var source := FileAccess.open(source_path, FileAccess.READ)
	if source == null:
		import_status = "CANNOT READ FILE"
		push_error("RYKO import could not read %s (error %d)" % [source_path, int(FileAccess.get_open_error())])
		queue_redraw()
		return
	var raw_text := source.get_as_text()
	source.close()
	var parsed := LevelDefinition.parse_json_text(raw_text)
	if not bool(parsed.get("valid", false)):
		import_status = "INVALID LEVEL JSON"
		push_error("RYKO import rejected %s: %s" % [source_path, str(parsed.get("errors", []))])
		queue_redraw()
		return

	var parsed_level: Dictionary = parsed.get("level", {}) as Dictionary
	var level_id := String(parsed_level.get("levelId", "")).strip_edges()
	if level_id.is_empty():
		level_id = source_path.get_file().get_basename()
	level_id = _sanitize_level_id(level_id)
	if level_id.is_empty():
		import_status = "MISSING LEVEL ID"
		queue_redraw()
		return

	_ensure_user_levels_dir()
	var destination := USER_LEVELS_DIR.path_join("%s.json" % level_id)
	var output := FileAccess.open(destination, FileAccess.WRITE)
	if output == null:
		import_status = "CANNOT SAVE LEVEL"
		push_error("RYKO import could not write %s" % destination)
		queue_redraw()
		return
	output.store_string(raw_text)
	output.close()

	_refresh_catalog()
	for index in range(level_files.size()):
		if level_files[index] == destination:
			level_page = int(index / LEVELS_PER_PAGE)
			break
	import_status = "IMPORTED %s" % level_id.to_upper()
	print("RYKO local level imported: %s -> %s" % [source_path, destination])
	queue_redraw()


func _sanitize_level_id(value: String) -> String:
	var cleaned := value.strip_edges().to_lower()
	var regex := RegEx.new()
	if regex.compile("[^a-z0-9_-]") != OK:
		return cleaned
	cleaned = regex.sub(cleaned, "_", true)
	while cleaned.contains("__"):
		cleaned = cleaned.replace("__", "_")
	return cleaned.trim_prefix("_").trim_suffix("_")


func _draw_action_button(rect: Rect2, label: String, accent: Color) -> void:
	RykoFlatSpaceUi.draw_round_rect(self, rect, accent, 8.0)
	_draw_centered(label, rect.get_center(), 16, Color("#16181D") if accent == CORAL or accent == AMBER else CREAM)


func _draw_centered(text: String, center: Vector2, font_size: int, color: Color) -> void:
	var text_size := fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var baseline := center + Vector2(-text_size.x * 0.5, text_size.y * 0.34)
	draw_string(fallback_font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
