extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$hurt_kils.text = "defeated: %d / 8" % Global.kils
	if Global.kils >= 8:
		$Button.disabled = true
		$Button.self_modulate = Color.LAWN_GREEN
		$Button.text = "Completed"
	$block.text = "blocked: %d / 5" % Global.block
	if Global.block >= 5:
		$Button2.disabled = true
		$Button.self_modulate = Color.LAWN_GREEN
		$Button2.text = "Completed"
	$combo.text = "combo: %d / 3" % Global.combo_c
	if Global.combo_c >= 3:
		$Button3.disabled = true
		$Button3.self_modulate = Color.LAWN_GREEN
		$Button3.text = "Completed"
		
func _on_back_pressed() -> void:
	$"../Control".show()
	hide()


func _on_button_pressed() -> void:
	if Global.active:
		return
	else:
		Global.kils = 0
		Global.active = true


func _on_button_2_pressed() -> void:
	if Global.active or Global.block_a or Global.block >= 5:
		return
	Global.block = 0
	Global.block_a = true
	


func _on_button_3_pressed() -> void:
	if Global.active or Global.block_a or Global.combo_a or Global.combo_c >= 3:
		return
	Global.combo_c = 0
	Global.combo_a = true
