extends CharacterBody2D
signal health_changed(new_health)
enum {
	MOVE,
	ATTACK,
	ATTACK2,
	BLOCK,
	DAMAGE
}
const SPEED = 300.0
const JUMP_VELOCITY = -400.0
@onready var anim = $AnimatedSprite2D
@onready var combo_bar = $ComboBar
@onready var stats = $stats
var player_pos 
var state = MOVE
var combo = false
var sekund_stop := 0.0
var damage_basic = 10

func _ready() -> void:
	Xz.connect("enemy_attack", Callable(self,"_on_damage_recevied"))
func _physics_process(_delta: float) -> void:
	sekund_stop = maxf(0.0,sekund_stop - _delta)
	match state:
		MOVE:
			move_state()
		ATTACK:
			attack_state()
		ATTACK2:
			if not anim.is_playing():
				sekund_stop = 0.5
				state = MOVE
		BLOCK:
			block_state()
			
		DAMAGE:
			damage_state()
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * _delta
		
	if velocity.y > 0 and state == MOVE:
		anim.play("fall")
	if stats.health <= 0:
		set_physics_process(false)
		anim.play("death")
		await anim.animation_finished
		queue_free()
		get_tree().change_scene_to_file("res://menu.tscn")
		return

	move_and_slide() 
	stats.is_running = state == MOVE and is_on_floor() and not is_zero_approx(velocity.x)
	player_pos = self.position
	Xz.emit_signal("player_attack",player_pos)
	 
func move_state ():
	if stats.xhash:
		velocity.x = 0
		if is_on_floor():
			anim.play("idle")
		return
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
		if velocity.y == 0:
			anim.play("run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if velocity.y == 0:
			anim.play("idle")
			
	if direction == -1:
		anim.flip_h = true
		$atack_direction/damage_mobs/HitBox.rotation_degrees = 180
	elif direction == 1:
		anim.flip_h = false
		$atack_direction/damage_mobs/HitBox.rotation_degrees = 0
	if Input.is_action_pressed("block"):
		state = BLOCK
	elif Input.is_action_just_pressed("attack") and sekund_stop<= 0 and stats.stamina_conc(stats.attack_c):
		state = ATTACK
		anim.play("attack")
	
func block_state():
	velocity.x = 0
	anim.play("block")
	if stats.xhash or not Input.is_action_pressed("block"):
		state = MOVE
func attack_state():
	velocity.x = 0
	if anim.is_playing():
		combo_bar.visible = anim.frame >= 3 and not combo
		if combo_bar.visible and Input.is_action_just_pressed("attack"):
			combo = true 
			combo_bar.hide()
		return
	combo_bar.hide()
	var can_combo: bool = combo and stats.stamina_conc(stats.combo_c)
	combo = false
	if can_combo:
		state = ATTACK2
		anim.play("attack1")
	else:
		sekund_stop = 0.5
		state = MOVE
func damage_state():
	velocity.x = 0
	anim.play("damage")
	await anim.animation_finished
	state = MOVE
func _on_damage_recevied (enemy_damage):
	if state == BLOCK and stats.stamina_conc(stats.block_c):
		enemy_damage /= 2 
	elif state != ATTACK and state != ATTACK:
		state = DAMAGE
	stats.health = maxi(0,stats.health-enemy_damage)
	health_changed.emit(stats.health)
func _on_hit_box_area_entered(area: Area2D) -> void:
	var damage: int = damage_basic
	if state == ATTACK2:
		damage = roundi(damage_basic * 1.3)
	print(area.name,damage)
	Xz.emit_signal("player_atack_1",damage)
	var mob_health = area.get_node_or_null("../../../mob_health")
	if mob_health:
		mob_health.call_deferred("take_damage" , damage)
func _on_animated_sprite_2d_frame_changed() -> void:
	var normal : bool = state == ATTACK and  anim.animation == &"attack" and anim.frame == 5
	var combo_h : bool = state == ATTACK2 and anim.animation == &"attack1" and anim.frame == 3
	$atack_direction/damage_mobs/HitBox.set_deferred("monitoring", normal or combo_h)
	$atack_direction/damage_mobs/HitBox/CollisionShape2D.set_deferred("disabled", not (normal or combo_h))
	 
