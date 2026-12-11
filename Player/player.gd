extends CharacterBody2D
@onready var recal_t = $stats/real_c
@onready var anim = $AnimatedSprite2D
@onready var stats = $stats
var block_y = false
var attacking = false
var combo_y = false
var d_t = 0
var d_d = 1
var recall_pos = Vector2.ZERO
var recall_t = 0
var attack_t = 0
@onready var timer_f = $stats/frost_c
var frost_t = 0
var frost = preload("res://frost.tscn")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Xz.enemy_attack.connect(damage)# Replace with function body.

func damage(damage1):
	if stats.health <= 0 :
		return
	if block_y and stats.stamina_conc(stats.block_c):
		stats.health -= damage1/2
		if Global.block_a:
			Global.block += 1
			if Global.block == 5:
				Global.gold += 25
				Global.block_a = false
	else:
		stats.health -= damage1
	if stats.health <= 0:
		stats.health = 0
		set_physics_process(false)
		anim.play("death")
		await anim.animation_finished
		get_tree().change_scene_to_file("res://game_over.tscn")
	elif not attacking:
		anim.play("damage")
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	attack_t -= delta
	recall_t -= delta
	frost_t -= delta
	d_t -= delta
	var direct = Input.get_axis("left","right")
	velocity.x = direct * Global.spped
		

	if not is_on_floor():
		velocity += get_gravity()* delta
	if Input.is_action_pressed("block"):
		velocity.x = 0
		block_y = true
	else:
		block_y = false
	if attacking:
		velocity.x = 0
	if Input.is_action_just_pressed("dash") and d_t <= 0 and not attacking and not block_y and not Global.h_relic and stats.stamina_conc(30):
		d_t = 0.15
		if anim.flip_h:
			d_d = -1
		else:
			d_d = 1
	if d_t > 0 and not attacking and not block_y:
		velocity.x = d_d * Global.spped * 3
		direct = d_d
	if Input.is_action_just_pressed("tp"):
		if recall_t > 0:
			global_position = recall_pos
			velocity = Vector2.ZERO
			recall_t = 0
			d_t = 0
		else:
			recall_pos = global_position 
			recall_t = 8
	move_and_slide()
	if Input.is_action_just_pressed("frost1") and frost_t <= 0:
		var b = frost.instantiate()
		if Global.frost_up:
			frost_t = 3
		else:
			frost_t = 5
		if anim.flip_h:
			b.direction = -1
		else:
			b.direction = 1
		get_tree().current_scene.add_child(b)
		b.global_position = global_position + Vector2(35 * b.direction ,-10)
	if recall_t > 0:
		recal_t.text = "RECALL [T] %ds" %ceili(recall_t)
	else:
		recal_t.text = "PLACE MARK [T]"
	if attacking:
		if anim.animation == "attack" and anim.frame >= 3 and Input.is_action_just_pressed("attack"):
			combo_y = true
		return
	if frost_t > 0:
		timer_f.text = "FROST [G] %ds"  %ceili(frost_t)
	else:
		timer_f.text = "FROST BOLT [G] READY"
	if block_y:
		anim.play("block")
		return
	else:
		pass
	if Input.is_action_just_pressed("attack") and attack_t <= 0 and stats.stamina_conc(stats.attack_c):
		attacking = true
		anim.play("attack")
		await anim.animation_finished
		if stats.health > 0 and combo_y and stats.stamina_conc(stats.combo_c):
			anim.play("attack1")
			await anim.animation_finished
		combo_y = false
		attack_t = 0.5
		attacking = false
		return
	if velocity.y > 0:
		anim.play("fall")
	else:
		if is_zero_approx(get_real_velocity().x):
			anim.play("idle")
		else:
			if direct < 0:
				anim.flip_h = true
				$atack_direction/damage_mobs/HitBox.rotation_degrees = 180
			else:
				anim.flip_h = false
				$atack_direction/damage_mobs/HitBox.rotation_degrees = 0
			anim.play("run")
			


func _on_animated_sprite_2d_frame_changed() -> void:
	if anim.animation == "attack" and anim.frame == 5 or anim.animation == "attack1" and anim.frame == 3:
		$atack_direction/damage_mobs/HitBox.monitoring = true
	else:
		$atack_direction/damage_mobs/HitBox.monitoring = false
		

func _on_hit_box_area_entered(area: Area2D) -> void:
	var mob_hp = area.get_node_or_null("../../../mob_health")
	if mob_hp:
		var damage12 = Global.damage
		if anim.animation == "attack1":
			damage12 *= 1.5
			if Global.combo_a:
				Global.combo_c += 1
				if Global.combo_c == 3:
					Global.gold += 30
					Global.combo_a = false
		mob_hp.call_deferred("take_damage" , damage12)
