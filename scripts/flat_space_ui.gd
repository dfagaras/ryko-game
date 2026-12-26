class_name RykoFlatSpaceUi
extends RefCounted

const BG := Color("#16181D")
const BG_DEEP := Color("#121418")
const BG_MIDNIGHT := Color("#16181D")
const ARENA := Color("#1D2027")
const PANEL := Color("#1D2027")
const PANEL_SOFT := Color("#252932")
const PANEL_DEEP := Color("#16181D")
const CREAM := Color("#F0ECE3")
const MUTED := Color("#878E9C")
const CORAL := Color("#E86155")
const CORAL_DEPTH := Color("#E86155")
const GOLD := Color("#F0ECE3")
const GOLD_DEPTH := Color("#C4C9D2")
const TEAL := Color("#C4C9D2")
const TEAL_DEPTH := Color("#878E9C")
const INDIGO := Color("#252932")
const PAUSE := Color("#252932")
const STAR := Color("#F0ECE3")
const PLANET_TEAL := Color("#C4C9D2")
const PLANET_CORAL := Color("#E86155")
const PLANET_GOLD := Color("#F0ECE3")
const PLANET_VIOLET := Color("#878E9C")
const RAIL := Color("#C4C9D2")
const RAIL_ACCENT := Color("#C4C9D2")


static func draw_round_rect(canvas: CanvasItem, rect: Rect2, color: Color, radius: float) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(int(round(radius)))
	style.anti_aliasing = true
	canvas.draw_style_box(style, rect)


static func draw_round_rect_border(
	canvas: CanvasItem,
	rect: Rect2,
	fill: Color,
	border: Color,
	radius: float,
	border_width: float
) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(int(round(border_width)))
	style.set_corner_radius_all(int(round(radius)))
	style.anti_aliasing = true
	canvas.draw_style_box(style, rect)


static func draw_depth_button(
	canvas: CanvasItem,
	rect: Rect2,
	fill: Color,
	_depth: Color,
	radius: float,
	pressed: bool = false
) -> Rect2:
	var face := rect
	if pressed:
		face.position.y += 2.0
	draw_round_rect(canvas, face, fill, radius)
	return face


static func draw_label(
	canvas: CanvasItem,
	font: Font,
	text: String,
	center: Vector2,
	font_size: int,
	color: Color
) -> void:
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var ascent := font.get_ascent(font_size)
	var descent := font.get_descent(font_size)
	var baseline := center + Vector2(-text_size.x * 0.5, (ascent - descent) * 0.5)
	canvas.draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


static func draw_nebula(canvas: CanvasItem, area: Rect2, _variant: int = 0) -> void:
	canvas.draw_rect(area, BG, true)


static func draw_title_scene(canvas: CanvasItem, area: Rect2) -> void:
	canvas.draw_rect(area, BG, true)


static func draw_arena(
	canvas: CanvasItem,
	left: float,
	right: float,
	top: float,
	bottom: float,
	flashes: Array
) -> void:
	var arena := Rect2(Vector2(left, top), Vector2(right - left, bottom - top))
	canvas.draw_rect(arena, ARENA, true)

	canvas.draw_polyline(
		PackedVector2Array([
			Vector2(left, bottom),
			Vector2(left, top),
			Vector2(right, top),
			Vector2(right, bottom)
		]),
		RAIL,
		2.5,
		true
	)

	var row_step := 92.0
	var tick_y := top + row_step
	while tick_y < bottom - 8.0:
		canvas.draw_line(Vector2(left, tick_y), Vector2(left + 8.0, tick_y), Color(RAIL, 0.55), 1.4, true)
		canvas.draw_line(Vector2(right - 8.0, tick_y), Vector2(right, tick_y), Color(RAIL, 0.55), 1.4, true)
		tick_y += row_step

	var dash_y := bottom - 28.0
	var dash_x := left + 10.0
	while dash_x < right - 10.0:
		canvas.draw_line(Vector2(dash_x, dash_y), Vector2(minf(dash_x + 8.0, right - 10.0), dash_y), Color(MUTED, 0.55), 1.2, true)
		dash_x += 14.0
	canvas.draw_line(Vector2(left, bottom), Vector2(right, bottom), CORAL, 3.0, true)

	for flash_variant in flashes:
		var flash: Dictionary = flash_variant
		var age := float(flash.get("age", 0.0))
		var life := 0.28
		if age >= life:
			continue
		var strength := 1.0 - age / life
		var point: Vector2 = flash.get("point", Vector2.ZERO)
		var side := String(flash.get("side", ""))
		var marker := point
		match side:
			"left":
				marker = Vector2(left, point.y)
			"right":
				marker = Vector2(right, point.y)
			"top":
				marker = Vector2(point.x, top)
		canvas.draw_circle(marker, 7.0 + 3.0 * strength, Color(CORAL, 0.22 + 0.35 * strength))
		canvas.draw_arc(marker, 6.0, 0.0, TAU, 18, Color(CORAL, 0.55 + 0.4 * strength), 1.8, true)
		canvas.draw_circle(marker, 2.4, CORAL)


static func draw_header_deck(
	canvas: CanvasItem,
	font: Font,
	bold_font: Font,
	score_text: String,
	round_text: String,
	balls_text: String,
	pause_rect: Rect2,
	header_height: float = 112.0
) -> void:
	var label_y := header_height * 0.24
	var value_y := header_height * 0.62
	draw_tracked_label(canvas, font, "SCORE", Vector2(28.0, label_y), 14, MUTED, 2.6)
	draw_label_left(canvas, bold_font, score_text, Vector2(28.0, value_y), 40, CREAM)

	draw_tracked_label(canvas, font, "ROUND", Vector2(360.0, label_y - 4.0), 14, MUTED, 2.6, true)
	var round_center := Vector2(360.0, value_y)
	var ring_radius := 26.0 if header_height >= 104.0 else 22.0
	canvas.draw_arc(round_center, ring_radius, 0.0, TAU, 36, CREAM, 2.0, true)
	draw_label(canvas, bold_font, round_text.pad_zeros(2), round_center, 20, CREAM)
	canvas.draw_circle(round_center + Vector2(0.0, ring_radius), 3.0, CORAL)

	draw_tracked_label(canvas, font, "BALLS", Vector2(536.0, label_y), 14, MUTED, 2.6, true)
	canvas.draw_circle(Vector2(500.0, value_y), 4.2, CREAM)
	draw_label(canvas, bold_font, balls_text, Vector2(540.0, value_y), 28, CREAM)
	var divider_x := 604.0
	canvas.draw_line(
		Vector2(divider_x, header_height * 0.28),
		Vector2(divider_x, header_height * 0.78),
		Color(MUTED, 0.55),
		1.2,
		true
	)
	draw_pause_icon(canvas, pause_rect.get_center(), CREAM)


static func draw_footer_deck(
	canvas: CanvasItem,
	font: Font,
	_deck: Rect2,
	track: Rect2,
	_needle_position: float,
	speed_labels: Array,
	selected_speed: int,
	recall_rect: Rect2,
	recall_enabled: bool
) -> void:
	draw_tracked_label(canvas, font, "SPEED", Vector2(track.position.x, track.position.y - 22.0), 14, MUTED, 2.4)
	draw_round_rect_border(canvas, track, Color("#1A1D23"), Color(MUTED, 0.35), 12.0, 1.4)
	var slot_width := track.size.x / float(speed_labels.size())
	for speed_index in range(speed_labels.size()):
		var slot := Rect2(
			track.position + Vector2(slot_width * float(speed_index) + 4.0, 4.0),
			Vector2(slot_width - 8.0, track.size.y - 8.0)
		)
		var selected := speed_index == selected_speed
		if selected:
			draw_round_rect(canvas, slot, CREAM, 8.0)
		draw_label(
			canvas,
			font,
			String(speed_labels[speed_index]),
			slot.get_center(),
			17,
			BG if selected else Color(CREAM, 0.78)
		)

	var fill := CORAL if recall_enabled else Color("#2A2E36")
	draw_round_rect(canvas, recall_rect, fill, 12.0)
	var ink := BG if recall_enabled else Color(CREAM, 0.72)
	var icon_center := recall_rect.get_center() + Vector2(-42.0, 0.0)
	canvas.draw_line(icon_center + Vector2(0.0, -8.0), icon_center + Vector2(0.0, 6.0), ink, 2.2, true)
	canvas.draw_colored_polygon(PackedVector2Array([
		icon_center + Vector2(-6.0, 2.0),
		icon_center + Vector2(6.0, 2.0),
		icon_center + Vector2(0.0, 10.0)
	]), ink)
	draw_label(canvas, font, "RECALL", recall_rect.get_center() + Vector2(16.0, 0.0), 18, ink)


static func draw_label_left(
	canvas: CanvasItem,
	font: Font,
	text: String,
	origin: Vector2,
	font_size: int,
	color: Color
) -> void:
	var ascent := font.get_ascent(font_size)
	var descent := font.get_descent(font_size)
	var baseline := origin + Vector2(0.0, (ascent - descent) * 0.5)
	canvas.draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


static func draw_tracked_label(
	canvas: CanvasItem,
	font: Font,
	text: String,
	origin: Vector2,
	font_size: int,
	color: Color,
	tracking: float,
	centered: bool = false
) -> void:
	var widths: Array[float] = []
	var total := 0.0
	for index in range(text.length()):
		var glyph := text.substr(index, 1)
		var width := font.get_string_size(glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		widths.append(width)
		total += width
		if index < text.length() - 1:
			total += tracking
	var cursor_x := origin.x - total * 0.5 if centered else origin.x
	var ascent := font.get_ascent(font_size)
	var descent := font.get_descent(font_size)
	var baseline_y := origin.y + (ascent - descent) * 0.5
	for index in range(text.length()):
		canvas.draw_string(font, Vector2(cursor_x, baseline_y), text.substr(index, 1), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
		cursor_x += widths[index] + tracking


static func draw_pause_icon(canvas: CanvasItem, center: Vector2, color: Color) -> void:
	canvas.draw_rect(Rect2(center + Vector2(-8.0, -11.0), Vector2(3.6, 22.0)), color, true)
	canvas.draw_rect(Rect2(center + Vector2(4.4, -11.0), Vector2(3.6, 22.0)), color, true)


static func draw_speaker_icon(canvas: CanvasItem, center: Vector2, color: Color, muted: bool) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([
		center + Vector2(-10.0, -5.0),
		center + Vector2(-4.0, -5.0),
		center + Vector2(3.0, -12.0),
		center + Vector2(3.0, 12.0),
		center + Vector2(-4.0, 5.0),
		center + Vector2(-10.0, 5.0)
	]), color)
	if muted:
		canvas.draw_line(center + Vector2(8.0, -7.0), center + Vector2(16.0, 7.0), color, 2.4, true)
		canvas.draw_line(center + Vector2(16.0, -7.0), center + Vector2(8.0, 7.0), color, 2.4, true)
	else:
		canvas.draw_arc(center + Vector2(4.0, 0.0), 8.0, -0.7, 0.7, 10, color, 2.2, true)
		canvas.draw_arc(center + Vector2(4.0, 0.0), 13.0, -0.8, 0.8, 12, color, 2.2, true)


static func draw_gear_icon(canvas: CanvasItem, center: Vector2, color: Color) -> void:
	canvas.draw_circle(center, 8.0, color)
	canvas.draw_circle(center, 3.6, PAUSE)
	for index in range(6):
		var angle := TAU * float(index) / 6.0
		var tip := center + Vector2(cos(angle), sin(angle)) * 13.0
		canvas.draw_circle(tip, 3.1, color)


static func draw_recall_icon(canvas: CanvasItem, center: Vector2, color: Color) -> void:
	canvas.draw_arc(center, 11.0, -PI * 0.15, PI * 1.45, 22, color, 3.2, true)
	var tip := center + Vector2(-10.0, -6.0)
	canvas.draw_colored_polygon(PackedVector2Array([
		tip,
		tip + Vector2(9.0, -1.0),
		tip + Vector2(2.0, 8.0)
	]), color)


static func draw_logo(canvas: CanvasItem, font: Font, center: Vector2) -> void:
	draw_label(canvas, font, "RYKO", center, 78, CREAM)
	canvas.draw_circle(center + Vector2(0.0, 58.0), 3.2, CORAL)


static func draw_rocket(canvas: CanvasItem, origin: Vector2, rotation: float) -> void:
	canvas.draw_set_transform(origin, rotation, Vector2.ONE)
	canvas.draw_circle(Vector2.ZERO, 9.0, CREAM)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(0.0, -22.0),
		Vector2(7.0, -10.0),
		Vector2(-7.0, -10.0)
	]), CREAM)


