extends CharacterBody2D

var chaise = false
var speed = 100
@onready var anim = $AnimatedSprite2D
var alive = true
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	var player = $"../../Player/player"
	var dierection = (player.position - self.position).normalized()
	if alive:
		if chaise == true:
			velocity.x = dierection.x * speed
			anim.play("run")
			
		else:
			velocity.x = 0
			anim.play("idle")
			
		if dierection.x < 0:
			$AnimatedSprite2D.flip_h = true
		else:
			$AnimatedSprite2D.flip_h = false
		
		
	move_and_slide()
		
	

func _on_detector_body_entered(body: Node2D) -> void:
	if body.name == "player":
		chaise = true


func _on_detector_body_exited(body: Node2D) -> void:
	if body.name == "player":
		chaise = false
		
	


func _on_death_body_entered(body: Node2D) -> void:
	if body.name == "player":
		body.velocity.y -= 300
		death()
func _on_death_2_body_entered(body: Node2D) -> void:
	if body.name == "player":
		if alive == true:
			body.health -= 40
		death()
	
func death():
	alive = false
	anim.play("death")
	await anim.animation_finished
	queue_free()
	
