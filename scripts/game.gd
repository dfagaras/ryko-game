extends "res://scripts/main.gd"

const HEADER_FONT: Font = preload("res://assets/fonts/Oxanium-VariableFont_wght.ttf")
const HEADER_HEIGHT := 112.0
const HEADER_RECT := Rect2(0.0, 0.0, W, HEADER_HEIGHT)
const HEADER_BOARD_GAP := 54.0
const BOARD_FOOTER_GAP := 45.0
const FOOTER_VISUAL_TOP := 1108.0
const FOOTER_VISUAL_HEIGHT := 127.0
const SPEED_RECALL_GAP := 26.0
const RECALL_WIDTH := 228.0

const FOOTER_HEIGHT := 127.0
const FOOTER_Y := 1108.0
const FOOTER_CONTROL_SIZE := 108.0
const FOOTER_CONTROL_CENTER_Y := 1198.0
const FOOTER_SIDE_SCOPE_GAP := 116.0

var layout_header_height := HEADER_HEIGHT
var layout_header_gap := HEADER_BOARD_GAP
var layout_footer_gap := BOARD_FOOTER_GAP
var layout_control_height := 87.0
var layout_footer_height := FOOTER_VISUAL_HEIGHT

# Gameplay music stays deliberately below the ball/block SFX. Two players are
# used so tracks can overlap for a smooth equal-power crossfade instead of
# stopping and starting abruptly.
const MUSIC_TRACKS := [
	preload("res://assets/music/ryko_track_01.mp3"),
	preload("res://assets/music/ryko_track_02.mp3"),
	preload("res://assets/music/ryko_track_03.mp3"),
	preload("res://assets/music/ryko_track_04.mp3"),
	preload("res://assets/music/ryko_track_05.mp3"),
	preload("res://assets/music/ryko_track_06.mp3")
]
const MUSIC_VOLUME_DB := -19.0
const MUSIC_SILENT_DB := -80.0
const MUSIC_CROSSFADE_SECONDS := 6.0

var score: int = 0
var best_score: int = 0
var music_players: Array[AudioStreamPlayer] = []
var music_order: Array[int] = []
var music_order_position := 0
var music_active_player := 0
var music_current_track_index := -1
var music_next_track_index := -1
var music_crossfade_active := false
var music_crossfade_elapsed := 0.0
var music_rng := RandomNumberGenerator.new()


func _ready() -> void:
	super._ready()
	_load_best_score()
	_setup_music_playlist()


func _process(delta: float) -> void:
	_update_music_playlist(delta)


func _setup_music_playlist() -> void:
	music_rng.randomize()
	for index in range(2):
		var player := AudioStreamPlayer.new()
		player.name = "MusicPlayer%d" % (index + 1)
		player.volume_db = MUSIC_SILENT_DB
		add_child(player)
		music_players.append(player)

	_build_music_order(-1)
	music_active_player = 0
	music_current_track_index = _take_next_music_track()
	var first_player := music_players[music_active_player]
	first_player.stream = MUSIC_TRACKS[music_current_track_index]
	first_player.volume_db = MUSIC_VOLUME_DB
	first_player.play()


func _build_music_order(previous_track: int) -> void:
	music_order.clear()
	for index in range(MUSIC_TRACKS.size()):
		music_order.append(index)

	# Fisher-Yates with a dedicated RNG keeps music randomization independent of
	# the seeded gameplay row/block generator.
	for index in range(music_order.size() - 1, 0, -1):
		var swap_index := music_rng.randi_range(0, index)
		var value := music_order[index]
		music_order[index] = music_order[swap_index]
		music_order[swap_index] = value

	# A freshly shuffled cycle must never immediately repeat the track that just
	# finished in the previous cycle.
	if music_order.size() > 1 and previous_track >= 0 and music_order[0] == previous_track:
		var value := music_order[0]
		music_order[0] = music_order[1]
		music_order[1] = value
	music_order_position = 0


func _take_next_music_track() -> int:
	if music_order_position >= music_order.size():
		_build_music_order(music_current_track_index)
	var track_index := music_order[music_order_position]
	music_order_position += 1
	return track_index


func _update_music_playlist(delta: float) -> void:
	if music_players.size() != 2 or music_current_track_index < 0:
		return

	if music_crossfade_active:
		music_crossfade_elapsed += delta
		var ratio := clampf(music_crossfade_elapsed / MUSIC_CROSSFADE_SECONDS, 0.0, 1.0)
		var base_linear := db_to_linear(MUSIC_VOLUME_DB)
		var outgoing_gain := cos(ratio * PI * 0.5) * base_linear
		var incoming_gain := sin(ratio * PI * 0.5) * base_linear
		var outgoing := music_players[music_active_player]
		var incoming_index := 1 - music_active_player
		var incoming := music_players[incoming_index]
		outgoing.volume_db = linear_to_db(maxf(outgoing_gain, 0.0001))
		incoming.volume_db = linear_to_db(maxf(incoming_gain, 0.0001))

		if ratio >= 1.0:
			outgoing.stop()
			outgoing.volume_db = MUSIC_SILENT_DB
			music_active_player = incoming_index
			music_current_track_index = music_next_track_index
			music_next_track_index = -1
			music_crossfade_active = false
			music_crossfade_elapsed = 0.0
			incoming.volume_db = MUSIC_VOLUME_DB
		return

	var active_player := music_players[music_active_player]
	if active_player.stream == null:
		return

	var stream_length := active_player.stream.get_length()
	var remaining := stream_length - active_player.get_playback_position()
	if stream_length > MUSIC_CROSSFADE_SECONDS and remaining <= MUSIC_CROSSFADE_SECONDS:
		_start_music_crossfade()
	elif not active_player.playing:
		# Defensive fallback for a stream that ends before its reported duration.
		_start_music_crossfade()


func _start_music_crossfade() -> void:
	if music_crossfade_active or music_players.size() != 2:
		return
	music_next_track_index = _take_next_music_track()
	var incoming_index := 1 - music_active_player
	var incoming := music_players[incoming_index]
	incoming.stop()
	incoming.stream = MUSIC_TRACKS[music_next_track_index]
	incoming.volume_db = MUSIC_SILENT_DB
	incoming.play()
	music_crossfade_elapsed = 0.0
	music_crossfade_active = true


func _update_responsive_layout() -> void:
	super._update_responsive_layout()
	var safe_insets := _safe_vertical_insets(layout_viewport_size)
	var safe_top := safe_insets.x
	var safe_bottom := layout_viewport_size.y - safe_insets.y
	_fit_chrome_metrics(safe_bottom - safe_top)
	var board_height := LAUNCH_LINE_Y - BOARD_TOP
	var composition_height := layout_header_height + layout_header_gap + board_height + layout_footer_gap + layout_footer_height
	var composition_top := safe_top + maxf(0.0, (safe_bottom - safe_top - composition_height) * 0.5)

	# Keep header, board, and footer as one stack. Tall screens get the airy
	# gaps; shorter screens clamp that extra padding so the stack stays on screen.
	layout_board_y_offset = composition_top + layout_header_height + layout_header_gap - BOARD_TOP
	layout_header_y_offset = composition_top
	layout_footer_y_offset = layout_board_y_offset + LAUNCH_LINE_Y + layout_footer_gap - FOOTER_VISUAL_TOP


func _fit_chrome_metrics(available_height: float) -> void:
	layout_header_height = HEADER_HEIGHT
	layout_header_gap = HEADER_BOARD_GAP
	layout_footer_gap = BOARD_FOOTER_GAP
	layout_control_height = 87.0
	layout_footer_height = 40.0 + layout_control_height

	var board_height := LAUNCH_LINE_Y - BOARD_TOP
	var needed := layout_header_height + layout_header_gap + board_height + layout_footer_gap + layout_footer_height
	var overflow := needed + 16.0 - available_height
	if overflow <= 0.0:
		return

	var header_gap_room := layout_header_gap - 22.0
	var footer_gap_room := layout_footer_gap - 18.0
	var gap_room := header_gap_room + footer_gap_room
	var gap_cut := minf(overflow, gap_room)
	if gap_room > 0.0 and gap_cut > 0.0:
		layout_header_gap -= gap_cut * (header_gap_room / gap_room)
		layout_footer_gap -= gap_cut * (footer_gap_room / gap_room)
	overflow -= gap_cut
	if overflow <= 0.0:
		return

	var control_cut := minf(overflow, layout_control_height - 58.0)
	layout_control_height -= control_cut
	layout_footer_height = 40.0 + layout_control_height
	overflow -= control_cut
	if overflow <= 0.0:
		return

	layout_header_height -= minf(overflow, layout_header_height - 90.0)


func _start_new_run() -> void:
	score = 0
	super._start_new_run()


func _hit_block(body: StaticBody2D) -> void:
	# Every destruction path, including Ion, Ghost and Supernova, ends here.
	var index := int(body.get_meta("block_index", -1))
	var destroys_block := false
	if index >= 0 and index < blocks.size():
		var item := blocks[index]
		var block_body: StaticBody2D = item["body"] as StaticBody2D
		if is_instance_valid(block_body):
			destroys_block = int(item["hp"]) == 1

	super._hit_block(body)

	if destroys_block:
		# Simple MVP score: blocks destroyed × current round × 10.
		score += turn * 10
		_store_best_score()


func _load_best_score() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		best_score = 0
		return
	best_score = maxi(0, int(config.get_value("progress", "best_score", 0)))


func _save_settings() -> void:
	super._save_settings()
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("progress", "best_score", best_score)
	config.save(SETTINGS_PATH)


func _store_best_score() -> void:
	if score <= best_score:
		return
	best_score = score
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("visual", "background", selected_background)
	config.set_value("audio", "ball_sound", selected_ball_sound)
	config.set_value("gameplay", "ball_speed", selected_ball_speed)
	config.set_value("progress", "best_score", best_score)
	config.save(SETTINGS_PATH)


func _draw_header() -> void:
	RykoFlatSpaceUi.draw_label(self, HEADER_FONT, "SCORE", Vector2(86.0, 28.0), 13, Color(RykoFlatSpaceUi.MUTED, 0.95))
	RykoFlatSpaceUi.draw_label(self, HEADER_FONT, _format_score(score), Vector2(86.0, 62.0), 30, RykoFlatSpaceUi.CREAM)
	RykoFlatSpaceUi.draw_round_rect(self, Rect2(246.0, 28.0, 228.0, 52.0), RykoFlatSpaceUi.PANEL, 26.0)
	RykoFlatSpaceUi.draw_label(self, HEADER_FONT, "ROUND %d" % turn, Vector2(W * 0.5, 54.0), 22, RykoFlatSpaceUi.CREAM)
	draw_circle(Vector2(548.0, 54.0), 8.0, RykoFlatSpaceUi.CREAM)
	RykoFlatSpaceUi.draw_label(self, HEADER_FONT, "x%d" % ball_count, Vector2(592.0, 54.0), 22, RykoFlatSpaceUi.CREAM)
	RykoFlatSpaceUi.draw_round_rect(self, _menu_button_rect(), RykoFlatSpaceUi.PAUSE, 16.0)
	RykoFlatSpaceUi.draw_pause_icon(self, _menu_button_rect().get_center(), RykoFlatSpaceUi.CREAM)


func _draw_header_value(
	text: String,
	value_rect: Rect2,
	preferred_font_size: int,
	minimum_font_size: int,
	color: Color
) -> void:
	var font_size := preferred_font_size
	var text_size := HEADER_FONT.get_string_size(
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size
	)

	# Preserve the natural glyph width. Only reduce font size when the complete
	# value genuinely no longer fits inside its physical display window.
	while font_size > minimum_font_size and (
		text_size.x > value_rect.size.x - 4.0
		or text_size.y > value_rect.size.y - 2.0
	):
		font_size -= 1
		text_size = HEADER_FONT.get_string_size(
			text,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			font_size
		)

	var center := value_rect.get_center()
	var baseline := center + Vector2(-text_size.x * 0.5, text_size.y * 0.34)
	draw_string(
		HEADER_FONT,
		baseline,
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		color
	)


func _footer_rect() -> Rect2:
	# The footer is intentionally viewport-wide. Because the game content itself
	# is centered inside a logical 720px canvas, extend the local footer in both
	# directions by layout_content_x to reach the physical phone edges.
	return Rect2(
		Vector2(-layout_content_x, FOOTER_Y),
		Vector2(layout_viewport_size.x, layout_footer_height)
	)


func _draw_footer() -> void:
	var deck := Rect2(Vector2(BOARD_LEFT, FOOTER_VISUAL_TOP), Vector2(BOARD_RIGHT - BOARD_LEFT, layout_footer_height))
	RykoFlatSpaceUi.draw_footer_deck(
		self,
		HEADER_FONT,
		deck,
		_radio_speed_track_rect(),
		speed_needle_position,
		BALL_SPEED_LABELS,
		selected_ball_speed,
		_recall_button_rect(),
		state == TurnState.FIRING
	)


func _menu_button_rect() -> Rect2:
	var button_height := minf(58.0, layout_header_height - 16.0)
	return Rect2(
		Vector2(632.0, (layout_header_height - button_height) * 0.5),
		Vector2(60.0, button_height)
	)


func _speed_bar_width() -> float:
	return BOARD_RIGHT - BOARD_LEFT - SPEED_RECALL_GAP - RECALL_WIDTH


func _recall_button_rect() -> Rect2:
	var track := _radio_speed_track_rect()
	return Rect2(
		Vector2(track.end.x + SPEED_RECALL_GAP, track.position.y),
		Vector2(RECALL_WIDTH, layout_control_height)
	)


func _speed_module_rect() -> Rect2:
	return Rect2(Vector2(BOARD_LEFT, FOOTER_VISUAL_TOP), Vector2(_speed_bar_width(), layout_footer_height))


func _radio_speed_track_rect() -> Rect2:
	var track_top := FOOTER_VISUAL_TOP + layout_footer_height - 8.0 - layout_control_height
	return Rect2(Vector2(BOARD_LEFT, track_top), Vector2(_speed_bar_width(), layout_control_height))


func _radio_speed_interaction_rect() -> Rect2:
	return _speed_module_rect()


func _draw_radio_console(_rect: Rect2) -> void:
	_draw_flat_recall_button()


func _format_score(value: int) -> String:
	var digits := str(maxi(0, value))
	var formatted := ""
	var group_size := 0
	for index in range(digits.length() - 1, -1, -1):
		formatted = digits.substr(index, 1) + formatted
		group_size += 1
		if group_size == 3 and index > 0:
			formatted = "," + formatted
			group_size = 0
	return formatted
