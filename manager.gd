extends Node

@onready var paused_menu = $"../CanvasLayer/PauseMenu"
var game_paused: bool  = false
var save_pass = "user://save_game.save"
@onready var player = $"../Player/player"
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		var hovo := get_viewport().gui_get_hovered_control()
		print("xz" , hovo.get_path() if hovo != null else "zero")
		game_paused = !game_paused
		
	if game_paused == true:
		get_tree().paused = true
		paused_menu.show()  
	else:
		get_tree().paused = false
		paused_menu.hide()
	
func _on_reume_pressed() -> void:
	game_paused = !game_paused

func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu.tscn")

func _on_button_pressed() -> void:
	game_paused = !game_paused 
	
	
func save_game ():
	var file = FileAccess.open(save_pass,FileAccess.WRITE )
	file.store_var(Global.gold)
	file.store_var(player.position.x)
	file.store_var(player.position.y)
func load_game ():
	var file = FileAccess.open(save_pass,FileAccess.READ)
	Global.gold = file.get_var(Global.gold)
	player.position.x = file.get_var(player.position.x)
	player.position.y = file.get_var(player.position.y)

func _on_load_pressed() -> void:
	load_game()
	game_paused = !game_paused

func _on_save_pressed() -> void:
	save_game()
	game_paused = !game_paused
