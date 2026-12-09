extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_button_pressed() -> void:
	if Global.gold >= 20:
		Global.damage += 5
		Global.gold -= 20

func _on_button_2_pressed() -> void:
	if Global.gold >= 15:
		Global.spped += 30
		Global.gold -= 15

func _on_button_3_pressed() -> void:
	hide()
	get_tree().paused = false

func _on_button_4_pressed() -> void:
	if Global.gold >= 25 and not Global.stamina_up:
		Global.gold -= 25
		Global.stamina_up = true

func _on_button_5_pressed() -> void:
	var stats = get_node_or_null("../../Player/player/stats")
	if Global.gold >= 10 and stats != null and  stats.heal(30):
		Global.gold -= 10


func _on_button_6_pressed() -> void:
	Global.gold += 100


func _on_button_7_pressed() -> void:
	$"../Contracts".show()
	hide()
	


func _on_button_8_pressed() -> void:
	if Global.gold >= 30 and not Global.frost_up:
		Global.gold -= 30
		Global.frost_up = true
		$Button8.text = "QUICK CAST\nPURCHASED"
		$Button8.disabled = true


func _on_button_9_pressed() -> void:
	if Global.gold >= 40 and not Global.frost_free:
		Global.gold -= 40
		Global.frost_free = true
		$Button9.text = "DEEP FREZE \n PURCHASED"
		$Button9.disabled = true
