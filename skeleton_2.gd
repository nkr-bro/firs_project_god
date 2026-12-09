extends  CharacterBody2D

enum {
	CHASE,
	ATTACK,
	DAMAGE,
	DEATH
}

@onready var anim = $AnimatedSprite2D
@onready var  attack_range = $mob_control/rangeata
@onready var hit_box = $mob_control/damage_mobs/HitBox

var player 
var state = CHASE
var time = 0.0
var damage = 20

func _ready() :
	anim.animation_finished.connect(finish_anim)
	hit_box.set_deferred("monitoring",false)
	
func _physics_process(delta: float) :
	if time >0:
		time -= delta
	if time > 0:
		anim.self_modulate = Color.RED
	else:
		anim.self_modulate = Color.WHITE
		
	velocity.x = 0.0
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if state == CHASE and is_instance_valid(player):
		if attack_range.overlaps_body(player):
			start_attack()
		else:
			chase_player()
			
	move_and_slide()
	
	
func chase_player() :
	var direction = global_position.direction_to(player.global_position)
	var spped = 80.0 
	if time > 0:
		spped = 40.0
	velocity.x = direction.x * spped
	face_player()
	anim.play("run")
	
func face_player():
	if not is_instance_valid(player) or player.global_position.x == global_position.x:
		return
		
	anim.flip_h = player.global_position.x <  global_position.x
	if anim.flip_h:
		$mob_control.rotation_degrees = 180.0
	else:
		$mob_control.rotation_degrees = 0.0
	
func start_attack():
	if state != CHASE:
		return
		
	state = ATTACK
	face_player()
	anim.play("atack")
	
func _on_rangeata_body_entered(body:Node2D) :
	if body == player:
		start_attack()
		
func _on_mob_health_damage_recevied() :
	if state == DEATH:
		return
		
	state = DAMAGE
	hit_box.set_deferred("monitoring",false)
	anim.stop()
	anim.play("damage")
	
func _on_mob_health_no_health() :
	if state == DEATH:
		return
	
	state = DEATH
	hit_box.set_deferred("monitoring",false)
	if Global.active and Global.kils < 8:
		Global.kils += 1
		
	Xz.enemy_died.emit(position)
	anim.play("death")
	
	
func finish_anim() -> void:
	match state:
		ATTACK,DAMAGE:
			state = CHASE
			hit_box.set_deferred("monitoring",false)
			anim.play("idle")
		DEATH:
			queue_free()
			
func _on_animated_sprite_2d_frame_changed() :
	if state == ATTACK and anim.animation == "atack":
		var is_hit = anim.frame == 5
		hit_box.set_deferred("monitoring",is_hit)
	
func _on_hit_box_area_entered(_area: Area2D) :
	if state == ATTACK:
		Xz.enemy_attack.emit(damage)
	
	
	
	
	
