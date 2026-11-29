extends CharacterBody2D
func _ready() -> void:
	var tween = get_tree().create_tween()
	tween.parallel().tween_property(self,"velocity",Vector2(randi_range(-70,70),-150),0.3)
	
func _physics_process(delta: float) -> void:
	move_and_slide() 
	if not is_on_floor():
		velocity.y = get_gravity().y * delta
	else:
		velocity.x = 0


func _on_detector_body_entered(body: Node2D) -> void:
	var tween = get_tree().create_tween()
	tween.parallel().tween_property(self,"velocity",Vector2(0,-150),0.3)
	tween.parallel().tween_property(self,"modulate",0.0,0.5)
	await get_tree().create_timer (0.5).timeout
	Global.gold += 1
	queue_free()
