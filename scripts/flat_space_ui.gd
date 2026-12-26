class_name RykoFlatSpaceUi
extends RefCounted

const BG := Color("#161533")
const BG_DEEP := Color("#100F28")
const PANEL := Color("#24224A")
const PANEL_SOFT := Color("#2F2C5C")
const PANEL_DEEP := Color("#1B1940")
const CREAM := Color("#F6F0E4")
const MUTED := Color("#B7B1D4")
const CORAL := Color("#FF6F6A")
const CORAL_DEPTH := Color("#D4534F")
const GOLD := Color("#F0C14B")
const GOLD_DEPTH := Color("#C9962E")
const INDIGO := Color("#3D3874")
const PAUSE := Color("#2A2758")
const STAR := Color("#F4EBD8")
const PLANET_TEAL := Color("#3EC6C0")
const PLANET_CORAL := Color("#FF7A72")
const PLANET_GOLD := Color("#F0C14B")
const PLANET_VIOLET := Color("#8B7AD6")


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
	canvas.draw_rect(area, BG, true)
	var shift := Vector2(float(variant) * 18.0, float(variant) * -12.0)
	var circles := [
		[Vector2(area.size.x * 0.18, area.size.y * 0.16) + shift, area.size.x * 0.42, Color("#2A2458", 0.55)],
		[Vector2(area.size.x * 0.86, area.size.y * 0.22) - shift, area.size.x * 0.38, Color("#3A2A68", 0.38)],
		[Vector2(area.size.x * 0.72, area.size.y * 0.78) + shift * 0.4, area.size.x * 0.46, Color("#241E4C", 0.50)],
		[Vector2(area.size.x * 0.12, area.size.y * 0.72) - shift * 0.3, area.size.x * 0.34, Color("#2C275C", 0.34)],
		[Vector2(area.size.x * 0.50, area.size.y * 0.48), area.size.x * 0.28, Color("#1E1A42", 0.28)]
	]
	for item in circles:
		canvas.draw_circle(area.position + item[0], float(item[1]), item[2])

	for index in range(42):
		var seed_value := float(index + 3 + variant * 11)
		var unit_x := fposmod(sin(seed_value * 12.9898) * 43758.5453, 1.0)
		var unit_y := fposmod(sin(seed_value * 78.233) * 24634.6345, 1.0)
		var point := area.position + Vector2(unit_x * area.size.x, unit_y * area.size.y)
		var radius := 1.1 + float(index % 3) * 0.55
		var alpha := 0.28 + float(index % 4) * 0.10
		canvas.draw_circle(point, radius, Color(STAR, alpha))
		if index % 7 == 0:
			canvas.draw_line(point + Vector2(-4.0, 0.0), point + Vector2(4.0, 0.0), Color(STAR, 0.34), 1.0, true)
			canvas.draw_line(point + Vector2(0.0, -4.0), point + Vector2(0.0, 4.0), Color(STAR, 0.34), 1.0, true)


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
	canvas.draw_arc(center + Vector2(0.0, 8.0), 118.0, PI * 0.12, PI * 0.88, 36, Color(GOLD, 0.72), 3.0, true)
	canvas.draw_arc(center + Vector2(0.0, 8.0), 118.0, PI * 1.12, PI * 1.88, 36, Color(GOLD, 0.72), 3.0, true)
	canvas.draw_circle(center + Vector2(-108.0, 28.0), 9.0, PLANET_CORAL)
	canvas.draw_circle(center + Vector2(112.0, -18.0), 13.0, PLANET_TEAL)
	canvas.draw_circle(center + Vector2(104.0, -24.0), 4.0, Color(CREAM, 0.55))
	draw_label(canvas, font, "RYKO", center, 78, CREAM)
	var dots := [PLANET_CORAL, PLANET_GOLD, PLANET_TEAL, PLANET_VIOLET]
	for index in range(dots.size()):
		canvas.draw_circle(center + Vector2(-27.0 + float(index) * 18.0, 58.0), 4.2, dots[index])


static func draw_rocket(canvas: CanvasItem, origin: Vector2, rotation: float) -> void:
	canvas.draw_set_transform(origin, rotation, Vector2.ONE)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-16.0, -8.0), Vector2(-28.0, 10.0), Vector2(-10.0, 4.0)
	]), CORAL)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(16.0, -8.0), Vector2(28.0, 10.0), Vector2(10.0, 4.0)
	]), CORAL)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(0.0, -62.0), Vector2(16.0, -18.0), Vector2(16.0, 10.0), Vector2(-16.0, 10.0), Vector2(-16.0, -18.0)
	]), CREAM)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(0.0, -62.0), Vector2(16.0, -18.0), Vector2(-16.0, -18.0)
	]), CORAL)
	canvas.draw_circle(Vector2(0.0, -8.0), 7.0, Color("#3D6DFF"))
	canvas.draw_circle(Vector2(0.0, -8.0), 3.4, CREAM)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-7.0, 10.0), Vector2(7.0, 10.0), Vector2(0.0, 24.0)
	]), GOLD)
