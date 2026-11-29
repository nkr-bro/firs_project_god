extends Node2D

var coin_preload = preload("res://character_body_2d.tscn")
func _ready() -> void:
	Xz.connect("enemy_died",Callable(self,"_on_enemy_died"))
	
func _on_enemy_died(enemy_position):
	for i in randi_range(1,5):
		coin_spawn(enemy_position)
	
func coin_spawn(pos):
	var money = coin_preload.instantiate()
	money.position = pos
	add_child(money)
