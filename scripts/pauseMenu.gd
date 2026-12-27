extends CanvasLayer

# Escape pauses the game and opens this menu. Escape again, or Resume, closes it.
# This node's Process Mode is "Always" so it keeps working while everything else is paused.

@onready var resume_button = $Menu/CenterContainer/VBoxContainer/Resume


func _ready() -> void:
	hide()


func _unhandled_input(event: InputEvent) -> void:
	# ui_cancel is Godot's built-in action for Escape
	if event.is_action_pressed("ui_cancel"):
		set_paused(not get_tree().paused)
		get_viewport().set_input_as_handled()


func set_paused(paused: bool) -> void:
	get_tree().paused = paused
	visible = paused
	
	if paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		# lets the arrow keys and Enter work too
		resume_button.grab_focus()
	else:
		# same mode test.gd uses while playing
		Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)


# Never leave the next scene frozen
func _exit_tree() -> void:
	get_tree().paused = false


func _on_resume_pressed() -> void:
	set_paused(false)


func _on_restart_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/MainGame.tscn")


func _on_quit_to_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/MainMenu.tscn")


func _on_quit_to_desktop_pressed() -> void:
	get_tree().quit()
