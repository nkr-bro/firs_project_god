extends CharacterBody2D

var player
var spped = 80
var yes_damage = false
var attack = false
var dead = false
var time = 0 
@onready var anim = $AnimatedSprite2D
@onready var hit_box = $mob_control/damage_mobs/HitBox
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_rangeata_body_entered(body: Node2D) -> void:
	if body.name == "player" and not dead:
		velocity.x = 0
		yes_damage = true
		anim.play("atack")
		await  get_tree().create_timer(0.25).timeout
		if yes_damage and anim.animation==	"atack" :
			if not hit_box.get_overlapping_areas().is_empty():
				Xz.enemy_attack.emit(20)
func _physics_process(delta: float) -> void:
	if time > 0:	
		time -= delta
	velocity.x = 0
	spped = 80
	if time > 0:
		spped = 40
	
	if is_instance_valid(player) and not yes_damage:
		var o_x = player.global_position.x - global_position.x
		velocity.x = signf(o_x) * spped
	if not is_on_floor():
		velocity += get_gravity() * delta
	if not yes_damage:
		if velocity.x < 0:
			anim.flip_h = true
			$mob_control.rotation_degrees = 180
			anim.play("run")
		elif velocity.x == 0:
			anim.play("idle")
		else:
			anim.flip_h = false
			$mob_control.rotation_degrees = 0
			anim.play("run")
			
	move_and_slide()


func _on_rangeata_body_exited(body: Node2D) -> void:
	if body.name == "player":
		velocity.x = 0
		yes_damage = false


func _on_mob_health_damage_recevied() -> void:
	if dead:
		return
	anim.play("damage")

func _on_mob_health_no_health() -> void:
	if dead:
		return
	else:
		dead = true
	set_physics_process(false)
	if Global.active and Global.kils < 8:
		Global.kils += 1
	Xz.enemy_died.emit(position)
	anim.play("death")
	await anim.animation_finished
	queue_free()
	
