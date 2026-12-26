class_name RykoFlatSpaceUi
extends RefCounted

const BG := Color("#161533")
const BG_DEEP := Color("#0C0B22")
const BG_MIDNIGHT := Color("#090818")
const ARENA := Color("#100E2C")
const PANEL := Color("#24224A")
const PANEL_SOFT := Color("#2F2C5C")
const PANEL_DEEP := Color("#1B1940")
const CREAM := Color("#F6F0E4")
const MUTED := Color("#B7B1D4")
const CORAL := Color("#FF6F6A")
const CORAL_DEPTH := Color("#D4534F")
const GOLD := Color("#F0C14B")
const GOLD_DEPTH := Color("#C9962E")
const TEAL := Color("#3EC6C0")
const TEAL_DEPTH := Color("#2A9A96")
const INDIGO := Color("#3D3874")
const PAUSE := Color("#2A2758")
const STAR := Color("#F4EBD8")
const PLANET_TEAL := Color("#3EC6C0")
const PLANET_CORAL := Color("#FF7A72")
const PLANET_GOLD := Color("#F0C14B")
const PLANET_VIOLET := Color("#8B7AD6")
const RAIL := Color("#F3E7C8")
const RAIL_ACCENT := Color("#5EE0D8")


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
	depth: Color,
	radius: float,
	pressed: bool = false
) -> Rect2:
	var face := rect
	if pressed:
		face.position.y += 4.0
	else:
		draw_round_rect(canvas, Rect2(rect.position + Vector2(0.0, 7.0), rect.size), depth, radius)
	draw_round_rect(canvas, face, fill, radius)
	draw_round_rect(
		canvas,
		Rect2(face.position + Vector2(10.0, 5.0), Vector2(face.size.x - 20.0, 8.0)),
		Color(CREAM, 0.16),
		4.0
	)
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


static func draw_nebula(canvas: CanvasItem, area: Rect2, variant: int = 0) -> void:
	_draw_vertical_gradient(canvas, area, Color("#1C1844"), BG_MIDNIGHT)
	var drift := Vector2(float(variant) * 10.0, float(variant) * -8.0)
	_draw_soft_wisp(canvas, area.position + Vector2(area.size.x * 0.22, area.size.y * 0.18) + drift, Vector2(210.0, 120.0), Color("#3A2F78", 0.16))
	_draw_soft_wisp(canvas, area.position + Vector2(area.size.x * 0.78, area.size.y * 0.28) - drift, Vector2(190.0, 140.0), Color("#2A4A78", 0.12))
	_draw_soft_wisp(canvas, area.position + Vector2(area.size.x * 0.58, area.size.y * 0.72) + drift * 0.4, Vector2(240.0, 130.0), Color("#4A2A62", 0.11))
	_draw_soft_wisp(canvas, area.position + Vector2(area.size.x * 0.18, area.size.y * 0.78), Vector2(160.0, 100.0), Color("#1E4A62", 0.10))

	var time := float(Time.get_ticks_msec()) * 0.001
	for index in range(56):
		var seed_value := float(index + 3 + variant * 11)
		var unit_x := fposmod(sin(seed_value * 12.9898) * 43758.5453, 1.0)
		var unit_y := fposmod(sin(seed_value * 78.233) * 24634.6345, 1.0)
		var point := area.position + Vector2(unit_x * area.size.x, unit_y * area.size.y)
		var twinkle := 0.55 + 0.45 * sin(time * (1.1 + float(index % 5) * 0.35) + seed_value)
		var radius := 0.9 + float(index % 4) * 0.45
		canvas.draw_circle(point, radius, Color(STAR, 0.18 + 0.28 * twinkle))
		if index % 8 == 0:
			_draw_sparkle(canvas, point, 3.4 + float(index % 3), Color(STAR, 0.22 + 0.28 * twinkle))

	_draw_ringed_planet(canvas, area.position + Vector2(area.size.x * 0.90, area.size.y * 0.08), 22.0, Color("#E7A15A", 0.42), Color("#F0C14B", 0.28))
	_draw_crescent(canvas, area.position + Vector2(area.size.x * 0.10, area.size.y * 0.93), 16.0, Color("#D9D2F2", 0.42))
	canvas.draw_arc(
		area.position + Vector2(area.size.x * 0.90, area.size.y * 0.08),
		42.0,
		PI * 0.15,
		PI * 1.15,
		28,
		Color(TEAL, 0.12),
		1.4,
		true
	)


static func draw_title_scene(canvas: CanvasItem, area: Rect2) -> void:
	draw_nebula(canvas, area, 0)
	var planet := area.position + Vector2(area.size.x * 0.78, area.size.y * 0.22)
	_draw_ringed_planet(canvas, planet, 46.0, Color("#FF8A62"), Color("#F0C14B", 0.72))
	canvas.draw_circle(planet + Vector2(-58.0, 36.0), 8.0, PLANET_TEAL)
	canvas.draw_arc(planet, 78.0, -0.4, 2.4, 32, Color(CREAM, 0.22), 1.8, true)
	var trail_origin := area.position + Vector2(area.size.x * 0.18, area.size.y * 0.34)
	for index in range(7):
		var point := trail_origin + Vector2(float(index) * 16.0, sin(float(index) * 0.9) * 10.0)
		canvas.draw_circle(point, 2.2, Color(TEAL, 0.28 + float(index) * 0.06))
	_draw_sparkle(canvas, trail_origin + Vector2(118.0, 8.0), 7.0, Color(GOLD, 0.7))


static func draw_arena(
	canvas: CanvasItem,
	left: float,
	right: float,
	top: float,
	bottom: float,
	flashes: Array
) -> void:
	var arena := Rect2(Vector2(left, top), Vector2(right - left, bottom - top))
	canvas.draw_rect(arena, Color(ARENA, 0.72), true)
	canvas.draw_rect(arena.grow(-5.0), Color("#16143A", 0.28), true)

	var rail := Color(RAIL, 0.92)
	var accent := Color(RAIL_ACCENT, 0.95)
	canvas.draw_line(Vector2(left, top), Vector2(left, bottom), Color(BG_DEEP, 0.9), 10.0, true)
	canvas.draw_line(Vector2(right, top), Vector2(right, bottom), Color(BG_DEEP, 0.9), 10.0, true)
	canvas.draw_line(Vector2(left, top), Vector2(right, top), Color(BG_DEEP, 0.9), 10.0, true)
	canvas.draw_line(Vector2(left, top), Vector2(left, bottom), rail, 4.0, true)
	canvas.draw_line(Vector2(right, top), Vector2(right, bottom), rail, 4.0, true)
	canvas.draw_line(Vector2(left, top), Vector2(right, top), rail, 4.0, true)
	canvas.draw_line(Vector2(left + 5.0, top + 5.0), Vector2(left + 5.0, bottom - 4.0), Color(accent, 0.55), 1.6, true)
	canvas.draw_line(Vector2(right - 5.0, top + 5.0), Vector2(right - 5.0, bottom - 4.0), Color(accent, 0.55), 1.6, true)
	canvas.draw_line(Vector2(left + 5.0, top + 5.0), Vector2(right - 5.0, top + 5.0), Color(accent, 0.55), 1.6, true)

	_draw_corner_bracket(canvas, Vector2(left, top), Vector2(1, 1), accent)
	_draw_corner_bracket(canvas, Vector2(right, top), Vector2(-1, 1), accent)
	_draw_corner_bracket(canvas, Vector2(left, bottom), Vector2(1, -1), accent)
	_draw_corner_bracket(canvas, Vector2(right, bottom), Vector2(-1, -1), accent)

	canvas.draw_line(Vector2(left, bottom), Vector2(right, bottom), Color(CORAL, 0.88), 4.0, true)
	canvas.draw_line(Vector2(left, bottom - 5.0), Vector2(right, bottom - 5.0), Color(GOLD, 0.35), 1.5, true)
	for tick in range(8):
		var x := lerpf(left + 18.0, right - 18.0, float(tick) / 7.0)
		canvas.draw_line(Vector2(x, bottom - 8.0), Vector2(x, bottom + 2.0), Color(CREAM, 0.28), 1.4, true)

	for flash_variant in flashes:
		var flash: Dictionary = flash_variant
		var age := float(flash.get("age", 0.0))
		var life := 0.28
		if age >= life:
			continue
		var strength := 1.0 - age / life
		var point: Vector2 = flash.get("point", Vector2.ZERO)
		var side := String(flash.get("side", ""))
		var glow := Color(GOLD, 0.25 + 0.65 * strength)
		match side:
			"left":
				canvas.draw_line(Vector2(left, point.y - 28.0), Vector2(left, point.y + 28.0), glow, 7.0, true)
			"right":
				canvas.draw_line(Vector2(right, point.y - 28.0), Vector2(right, point.y + 28.0), glow, 7.0, true)
			"top":
				canvas.draw_line(Vector2(point.x - 28.0, top), Vector2(point.x + 28.0, top), glow, 7.0, true)
		canvas.draw_circle(point, 7.0 + 8.0 * strength, Color(CREAM, 0.18 * strength))
		_draw_sparkle(canvas, point, 8.0 + 6.0 * strength, Color(GOLD, 0.85 * strength))


static func draw_header_deck(
	canvas: CanvasItem,
	font: Font,
	bold_font: Font,
	score_text: String,
	round_text: String,
	balls_text: String,
	pause_rect: Rect2
) -> void:
	var deck := Rect2(14.0, 8.0, 692.0, 96.0)
	draw_round_rect(canvas, Rect2(deck.position + Vector2(0.0, 6.0), deck.size), Color(BG_DEEP, 0.85), 28.0)
	draw_round_rect(canvas, deck, Color("#221F4C"), 28.0)
	draw_round_rect(canvas, Rect2(deck.position + Vector2(8.0, 6.0), Vector2(deck.size.x - 16.0, 10.0)), Color(CREAM, 0.08), 6.0)
	canvas.draw_line(Vector2(36.0, 96.0), Vector2(684.0, 96.0), Color(TEAL, 0.35), 2.0, true)
	for tick in range(13):
		var x := 48.0 + float(tick) * 52.0
		canvas.draw_line(Vector2(x, 90.0), Vector2(x, 98.0), Color(CREAM, 0.22), 1.4, true)

	_draw_readout(canvas, font, bold_font, Rect2(28.0, 22.0, 168.0, 62.0), "SCORE", score_text, CORAL)
	_draw_readout(canvas, font, bold_font, Rect2(210.0, 22.0, 196.0, 62.0), "ROUND", round_text, TEAL)
	_draw_readout(canvas, font, bold_font, Rect2(420.0, 22.0, 150.0, 62.0), "BALLS", balls_text, GOLD)

	draw_round_rect(canvas, Rect2(pause_rect.position + Vector2(0.0, 4.0), pause_rect.size), Color(PANEL_DEEP), 16.0)
	draw_round_rect(canvas, pause_rect, Color("#343066"), 16.0)
	draw_pause_icon(canvas, pause_rect.get_center(), CREAM)
	canvas.draw_circle(Vector2(42.0, 22.0), 3.2, CORAL)
	canvas.draw_circle(Vector2(54.0, 22.0), 3.2, GOLD)
	canvas.draw_circle(Vector2(66.0, 22.0), 3.2, TEAL)


static func draw_footer_deck(
	canvas: CanvasItem,
	font: Font,
	deck: Rect2,
	track: Rect2,
	needle_position: float,
	speed_labels: Array,
	selected_speed: int,
	recall_rect: Rect2,
	recall_enabled: bool
) -> void:
	draw_round_rect(canvas, Rect2(deck.position + Vector2(0.0, 6.0), deck.size), Color(BG_DEEP, 0.9), 26.0)
	draw_round_rect(canvas, deck, Color("#221F4C"), 26.0)
	draw_round_rect(canvas, Rect2(deck.position + Vector2(10.0, 6.0), Vector2(deck.size.x - 20.0, 8.0)), Color(CREAM, 0.07), 5.0)

	var module := Rect2(track.position - Vector2(22.0, 46.0), Vector2(track.size.x + 44.0, 88.0))
	draw_round_rect(canvas, module, Color("#1A183C"), 20.0)
	draw_label(canvas, font, "SPEED", Vector2(module.position.x + 52.0, module.position.y + 20.0), 13, Color(MUTED, 0.95))
	var badge := Rect2(module.end.x - 78.0, module.position.y + 8.0, 64.0, 24.0)
	draw_round_rect(canvas, badge, Color(CORAL, 0.92), 12.0)
	var selected_label := String(speed_labels[clampi(selected_speed, 0, speed_labels.size() - 1)])
	draw_label(canvas, font, selected_label, badge.get_center(), 14, CREAM)

	draw_round_rect(canvas, Rect2(track.position + Vector2(0.0, 4.0), track.size), Color(BG_DEEP), 9.0)
	draw_round_rect(canvas, track, Color("#2C2858"), 9.0)
	var fill_width := track.size.x * clampf(needle_position, 0.0, 1.0)
	if fill_width > 4.0:
		draw_round_rect(canvas, Rect2(track.position, Vector2(fill_width, track.size.y)), Color(TEAL, 0.92), 9.0)
		draw_round_rect(
			canvas,
			Rect2(track.position + Vector2(maxf(0.0, fill_width - 28.0), 0.0), Vector2(minf(28.0, fill_width), track.size.y)),
			Color(CORAL, 0.88),
			9.0
		)
	for speed_index in range(speed_labels.size()):
		var ratio := float(speed_index) / float(maxi(1, speed_labels.size() - 1))
		var tick_x := lerpf(track.position.x, track.end.x, ratio)
		var selected := speed_index == selected_speed
		canvas.draw_circle(Vector2(tick_x, track.get_center().y), 3.2 if selected else 2.2, CREAM if selected else Color(CREAM, 0.45))
		draw_label(
			canvas,
			font,
			String(speed_labels[speed_index]),
			Vector2(tick_x, track.end.y + 14.0),
			11 if selected else 10,
			CREAM if selected else Color(MUTED, 0.9)
		)
	var thumb := Vector2(lerpf(track.position.x, track.end.x, clampf(needle_position, 0.0, 1.0)), track.get_center().y)
	canvas.draw_circle(thumb + Vector2(0.0, 2.0), 13.0, Color(BG_DEEP, 0.7))
	canvas.draw_circle(thumb, 12.0, GOLD)
	canvas.draw_circle(thumb, 6.0, CREAM)
	canvas.draw_circle(thumb + Vector2(-3.0, -3.0), 2.2, Color(CREAM, 0.7))

	var fill := CORAL if recall_enabled else Color("#3A3668")
	var depth := CORAL_DEPTH if recall_enabled else Color("#242148")
	var face := draw_depth_button(canvas, recall_rect, fill, depth, 22.0, false)
	var ink := CREAM if recall_enabled else Color(MUTED, 0.7)
	draw_recall_icon(canvas, face.get_center() + Vector2(-48.0, -1.0), ink)
	draw_label(canvas, font, "RECALL", face.get_center() + Vector2(18.0, -1.0), 18, ink)


static func draw_pause_icon(canvas: CanvasItem, center: Vector2, color: Color) -> void:
	canvas.draw_rect(Rect2(center + Vector2(-8.0, -10.0), Vector2(5.0, 20.0)), color, true)
	canvas.draw_rect(Rect2(center + Vector2(3.0, -10.0), Vector2(5.0, 20.0)), color, true)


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
	canvas.draw_circle(center + Vector2(0.0, 6.0), 92.0, Color("#2A2558", 0.55))
	canvas.draw_arc(center + Vector2(0.0, 8.0), 124.0, PI * 0.08, PI * 0.92, 40, Color(GOLD, 0.82), 3.4, true)
	canvas.draw_arc(center + Vector2(0.0, 8.0), 124.0, PI * 1.08, PI * 1.92, 40, Color(TEAL, 0.7), 3.0, true)
	canvas.draw_circle(center + Vector2(-118.0, 30.0), 10.0, PLANET_CORAL)
	canvas.draw_circle(center + Vector2(122.0, -16.0), 14.0, PLANET_TEAL)
	canvas.draw_circle(center + Vector2(114.0, -22.0), 4.5, Color(CREAM, 0.6))
	canvas.draw_arc(center + Vector2(122.0, -16.0), 22.0, 0.4, 2.6, 18, Color(GOLD, 0.7), 2.0, true)
	draw_label(canvas, font, "RYKO", center + Vector2(0.0, 3.0), 82, Color(BG_DEEP, 0.55))
	draw_label(canvas, font, "RYKO", center, 82, CREAM)
	var dots := [PLANET_CORAL, PLANET_GOLD, PLANET_TEAL, PLANET_VIOLET]
	for index in range(dots.size()):
		canvas.draw_circle(center + Vector2(-27.0 + float(index) * 18.0, 62.0), 4.4, dots[index])
	_draw_sparkle(canvas, center + Vector2(78.0, -48.0), 8.0, Color(GOLD, 0.8))


static func draw_rocket(canvas: CanvasItem, origin: Vector2, rotation: float) -> void:
	canvas.draw_set_transform(origin, rotation, Vector2.ONE)
	canvas.draw_circle(Vector2(0.0, 8.0), 22.0, Color(PANEL_DEEP, 0.9))
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-18.0, -6.0), Vector2(-34.0, 16.0), Vector2(-12.0, 8.0)
	]), CORAL)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(18.0, -6.0), Vector2(34.0, 16.0), Vector2(12.0, 8.0)
	]), CORAL)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-14.0, -4.0), Vector2(-24.0, 12.0), Vector2(-10.0, 6.0)
	]), Color("#FF9A78"))
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(14.0, -4.0), Vector2(24.0, 12.0), Vector2(10.0, 6.0)
	]), Color("#FF9A78"))
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(0.0, -74.0), Vector2(18.0, -22.0), Vector2(18.0, 14.0), Vector2(-18.0, 14.0), Vector2(-18.0, -22.0)
	]), CREAM)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(0.0, -74.0), Vector2(18.0, -22.0), Vector2(-18.0, -22.0)
	]), CORAL)
	canvas.draw_rect(Rect2(-18.0, -8.0, 36.0, 8.0), TEAL, true)
	canvas.draw_circle(Vector2(0.0, -6.0), 8.0, Color("#3D6DFF"))
	canvas.draw_circle(Vector2(-2.0, -8.0), 3.2, CREAM)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-9.0, 14.0), Vector2(9.0, 14.0), Vector2(5.0, 30.0), Vector2(-5.0, 30.0)
	]), GOLD)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-5.0, 28.0), Vector2(5.0, 28.0), Vector2(0.0, 40.0)
	]), Color("#FFB15A"))


static func _draw_readout(
	canvas: CanvasItem,
	font: Font,
	bold_font: Font,
	rect: Rect2,
	caption: String,
	value: String,
	accent: Color
) -> void:
	draw_round_rect(canvas, Rect2(rect.position + Vector2(0.0, 4.0), rect.size), Color(PANEL_DEEP), 18.0)
	draw_round_rect(canvas, rect, Color("#2C2858"), 18.0)
	canvas.draw_circle(rect.position + Vector2(16.0, 16.0), 3.4, accent)
	draw_label(canvas, font, caption, Vector2(rect.get_center().x + 6.0, rect.position.y + 18.0), 12, Color(MUTED, 0.95))
	draw_label(canvas, bold_font, value, Vector2(rect.get_center().x, rect.position.y + 42.0), 24, CREAM)


static func _draw_vertical_gradient(canvas: CanvasItem, area: Rect2, top: Color, bottom: Color) -> void:
	var points := PackedVector2Array([
		area.position,
		Vector2(area.end.x, area.position.y),
		area.end,
		Vector2(area.position.x, area.end.y)
	])
	canvas.draw_polygon(points, PackedColorArray([top, top, bottom, bottom]))


static func _draw_soft_wisp(canvas: CanvasItem, center: Vector2, radii: Vector2, color: Color) -> void:
	for layer in range(6):
		var scale := 1.0 - float(layer) * 0.12
		var alpha := color.a * (0.35 + float(layer) * 0.12)
		_draw_ellipse_fill(canvas, center, radii * scale, Color(color, alpha))


static func _draw_ellipse_fill(canvas: CanvasItem, center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(22):
		var angle := TAU * float(index) / 22.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	canvas.draw_colored_polygon(points, color)


static func _draw_sparkle(canvas: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	canvas.draw_line(center + Vector2(-radius, 0.0), center + Vector2(radius, 0.0), color, 1.4, true)
	canvas.draw_line(center + Vector2(0.0, -radius), center + Vector2(0.0, radius), color, 1.4, true)
	canvas.draw_circle(center, 1.3, color)


static func _draw_ringed_planet(canvas: CanvasItem, center: Vector2, radius: float, body: Color, ring: Color) -> void:
	canvas.draw_arc(center, radius * 1.55, PI * 0.15, PI * 0.95, 20, ring, 3.0, true)
	canvas.draw_circle(center, radius, body)
	canvas.draw_circle(center + Vector2(-radius * 0.28, -radius * 0.22), radius * 0.22, Color(CREAM, 0.28))
	canvas.draw_arc(center, radius * 1.55, PI * 1.15, PI * 1.95, 20, ring, 3.0, true)


static func _draw_crescent(canvas: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	canvas.draw_circle(center, radius, color)
	canvas.draw_circle(center + Vector2(radius * 0.42, -radius * 0.08), radius * 0.82, Color(BG_MIDNIGHT, 0.92))


static func _draw_corner_bracket(canvas: CanvasItem, corner: Vector2, direction: Vector2, color: Color) -> void:
	canvas.draw_line(corner, corner + Vector2(18.0 * direction.x, 0.0), color, 3.0, true)
	canvas.draw_line(corner, corner + Vector2(0.0, 18.0 * direction.y), color, 3.0, true)
