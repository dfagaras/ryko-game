extends "res://scripts/game.gd"

const OXANIUM_BASE: Font = preload("res://assets/fonts/Oxanium-VariableFont_wght.ttf")

var round_font := FontVariation.new()
var score_font := FontVariation.new()
var balls_font := FontVariation.new()
var hud_font := FontVariation.new()


func _ready() -> void:
	_configure_header_fonts()
	super._ready()


func _configure_header_fonts() -> void:
	var text_server := TextServerManager.get_primary_interface()
	var weight_tag := text_server.name_to_tag("wght")

	round_font.base_font = OXANIUM_BASE
	round_font.variation_opentype = {weight_tag: 700.0}

	score_font.base_font = OXANIUM_BASE
	score_font.variation_opentype = {weight_tag: 750.0}

	balls_font.base_font = OXANIUM_BASE
	balls_font.variation_opentype = {weight_tag: 700.0}

	hud_font.base_font = OXANIUM_BASE
	hud_font.variation_opentype = {weight_tag: 650.0}


func _draw_header() -> void:
	RykoFlatSpaceUi.draw_label(self, hud_font, "SCORE", Vector2(86.0, 28.0), 13, Color(RykoFlatSpaceUi.MUTED, 0.95))
	RykoFlatSpaceUi.draw_label(self, score_font, _format_score(score), Vector2(86.0, 62.0), 30, RykoFlatSpaceUi.CREAM)

	var round_rect := Rect2(246.0, 28.0, 228.0, 52.0)
	RykoFlatSpaceUi.draw_round_rect(self, round_rect, RykoFlatSpaceUi.PANEL, 26.0)
	RykoFlatSpaceUi.draw_label(self, round_font, "ROUND %d" % turn, round_rect.get_center(), 22, RykoFlatSpaceUi.CREAM)

	draw_circle(Vector2(548.0, 54.0), 8.0, RykoFlatSpaceUi.CREAM)
	RykoFlatSpaceUi.draw_label(self, balls_font, "x%d" % ball_count, Vector2(592.0, 54.0), 22, RykoFlatSpaceUi.CREAM)

	var pause_rect := _menu_button_rect()
	RykoFlatSpaceUi.draw_round_rect(self, pause_rect, RykoFlatSpaceUi.PAUSE, 16.0)
	RykoFlatSpaceUi.draw_pause_icon(self, pause_rect.get_center(), RykoFlatSpaceUi.CREAM)
