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
	RykoFlatSpaceUi.draw_header_deck(
		self,
		hud_font,
		score_font,
		_format_score(score),
		str(turn),
		"×%d" % ball_count,
		_menu_button_rect(),
		layout_header_height
	)
