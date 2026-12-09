extends CharacterBody2D
signal picked_up
var player_n = false
var up = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if player_n and not up and Input.is_action_just_pressed("pick"):
		up = true
		Global.h_relic = true
		hide()
		picked_up.emit()


func _on_body_entered(body: Node2D) -> void:
	pass


func _on_body_exited(body: Node2D) -> void:
	pass


func _on_pick_body_entered(body: Node2D) -> void:
	if body.name == "player":
		player_n = true
		print("entered")



func _on_pick_body_exited(body: Node2D) -> void:
	if body.name == "player":
		player_n = false
		print("Exit")
		
func _physics_process(delta: float) -> void:
	if up:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
