extends Control

const BACKGROUNDS = [
	"res://assets/main_menu/backgrounds/menu_close_up.png",
	"res://assets/main_menu/backgrounds/menu_sunset_ledge.png",
	"res://assets/main_menu/backgrounds/menu_giant_slime_night.png",
]

# Picked once per launch, so going back to the menu keeps the same one.
static var background := ""

func _ready():
	if background == "":
		background = BACKGROUNDS.pick_random()
	$TextureRect.texture = load(background)

func _on_start_game_pressed():
	get_tree().change_scene_to_file("res://scene/MainGame.tscn")

func _on_options_pressed():
	print("Options menu (not implemented yet)")

func _on_quit_game_pressed() -> void:
	get_tree().quit()
