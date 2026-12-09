extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$stats_r.text = "GAME OVER\n\nDay reached: %d\nSkeletons defeated: %d\nRelics delivered: %d" % [
		Global.day_r,
		Global.kils_r,
		Global.rel_r
	]
	await get_tree().create_timer(10.0).timeout
	get_tree().change_scene_to_file("res://menu.tscn")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
