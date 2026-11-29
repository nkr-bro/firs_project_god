extends CharacterBody2D
enum {
	IDLE,
	ATTACK,
	CHEISE,
	DAMAGE,
	DEATH,
	RECOVER
}
var state : int = 0:
	set(value):
		state = value
		match state:
			IDLE:
				idle_state()
			ATTACK:
				atack_state()
			DAMAGE:
				damage_state()
			DEATH:
				death_state()
			RECOVER:
				recover_state()
@onready var anim = $AnimatedSprite2D
@onready var sprite =  $AnimatedSprite2D
var player 
var direction
var health = 100
var damage = 20
func _ready() -> void:
	Xz.connect("player_attack" , Callable(self, "_on_player_position_update"))
	state = CHEISE
func _physics_process(_delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * _delta
	if state == CHEISE:
		chaise_state()
		for i in $mob_control/rangeata.get_overlapping_bodies():
			if i.name == &"player":
				state = ATTACK
				break
	if state != CHEISE:
		velocity.x = 0
	move_and_slide()
		


func _on_rangeata_body_entered(body: Node2D) -> void:
	state = ATTACK

func _on_player_position_update(player_pos):
	player = player_pos

func idle_state():
	anim.play("idle")
	state = CHEISE
	
func atack_state():
	anim.play("atack")
	await anim.animation_finished
	state = IDLE
	
	
func chaise_state():
	if player == null:
		return
		
	direction = (player - global_position).normalized()
	velocity.x = direction.x * 80
	anim.play("run")
	if direction.x < 0 :
		sprite.flip_h = true
		$mob_control.rotation_degrees = 180
	else:
		sprite.flip_h = false
		$mob_control.rotation_degrees = 0
	


func _on_hit_box_area_entered(area: Area2D) -> void:
	print(area.name)
	Xz.emit_signal("enemy_attack",damage)
	
	

func damage_state():
	anim.play("damage")
	await anim.animation_finished
	state = IDLE

func death_state():
	Xz.emit_signal("enemy_died",position)
	anim.play("death")
	await anim.animation_finished
	queue_free()
	
func recover_state():
	anim.play("recover")
	

func _on_mob_health_no_health() -> void:
	state = DEATH
	
	
func _on_mob_health_damage_recevied() -> void:
	state = IDLE
	state = DAMAGE


func _on_animated_sprite_2d_frame_changed() -> void:
	var svord : bool = state == ATTACK and anim.animation == &"atack" and anim.frame == 5
	$mob_control/damage_mobs/HitBox.set_deferred("monitoring",svord)	
