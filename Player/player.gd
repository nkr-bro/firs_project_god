extends CharacterBody2D
signal health_changed(new_health)
@onready var anim = $AnimatedSprite2D
@onready var stats = $stats
@onready var frost_c : Label = $stats/frost_c
@onready var real_c = $stats/real_c
var frost = preload("res://frost.tscn")
var is_block = false
var frost_col := 0.0
var is_atacking = false
var attack_yes := 0.0
var combo_yes = false
var hurt = false
var dash_yes := 0.0
var dash_dir = 1
var recal_pos = Vector2.ZERO
var recal_time = 0.0
func _ready() -> void:
	Xz.enemy_attack.connect(_on_damage_recevied)
func _physics_process(delta: float) -> void:
	frost_col = maxf(0.0,frost_col - delta)
	dash_yes = maxf(0.0,dash_yes-delta)
	attack_yes = maxf(0,attack_yes-delta)
	var direction = Input.get_axis("left","right")
	is_block =  Input.is_action_pressed("block") and not is_atacking
	if Input.is_action_just_pressed("dash") and dash_yes == 0 and not is_atacking and not is_block and not hurt and not stats.xhash and not Global.h_relic and stats.stamina_conc(30):
		dash_yes = 0.15
		dash_dir = -1 if anim.flip_h else 1 
	recal_time = maxf(0.0 , recal_time - delta)
	if Input.is_action_just_pressed("tp"):
		if recal_time> 0.0:
			global_position = recal_pos
			velocity = Vector2.ZERO
			dash_yes = 0.0
			recal_time = 0.0
		else:
			recal_pos = global_position
			recal_time = 8.0
	if recal_time> 0.0:
		real_c.text = "RECAL [T] %ds" % ceili(recal_time)
	else:
		real_c.text = "PLACE MARK [T]"
	if Input.is_action_just_pressed("frost1") and frost_col <= 0.0:
		frost_col = 3.0 if Global.frost_up else 5
		var b = frost.instantiate()
		b.direction = -1 if anim.flip_h else 1
		get_tree().current_scene.add_child(b)
		b.global_position = global_position + Vector2(35 * b.direction,-10)
	if frost_col > 0.0:
		frost_c.text = "FROST BOLT [G] %ds" % ceili(frost_col)
	else:
		frost_c.text = "FROST BOLT [G] READY"
		
	if is_atacking or is_block or hurt:
		velocity.x = 0
	elif dash_yes > 0.0:
		velocity.x = dash_dir * Global.spped * 3
	elif stats.xhash:
		velocity.x = 0
	else:
		velocity.x = direction * Global.spped
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	if dash_yes > 0.0:
		stats.is_running  = false
	else:
		stats.is_running = is_on_floor() and not is_zero_approx(get_real_velocity().x)
	if hurt:
		return
	if is_block:
		anim.play("block")
		return
	if is_atacking and anim.frame >= 3 and anim.animation == "attack" and Input.is_action_just_pressed("attack"):
		combo_yes = true
		print(combo_yes)
		pass
	if not is_atacking:
		if not is_on_floor() and velocity.y > 0 :
			anim.play("fall")
		elif stats.is_running and direction >0:
			anim.flip_h = false
			$atack_direction/damage_mobs/HitBox.rotation_degrees = 0
			anim.play("run")
		elif stats.is_running and direction < 0:
			anim.flip_h = true
			$atack_direction/damage_mobs/HitBox.rotation_degrees = 180
			anim.play("run")
		elif is_on_floor():
			anim.play("idle")
		if Input.is_action_just_pressed("attack") and attack_yes <= 0.0 and stats.stamina_conc(stats.attack_c):
			is_atacking = true
			anim.play("attack")
			await anim.animation_finished
			if stats.health > 0 and combo_yes and stats.stamina_conc(stats.combo_c):
				anim.play("attack1")
				await anim.animation_finished
			combo_yes = false
			attack_yes = 0.5
			is_atacking = false
	


func _on_hit_box_area_entered(area: Area2D) -> void:
	print(area.name)
	var mob_hp = area.get_node_or_null("../../../mob_health")
	
	if mob_hp:
		var damage = Global.damage
		
		if anim.animation == "attack1":
			damage = roundi(damage * 1.5)
		else:
			damage = Global.damage
	
		if Global.combo_a and anim.animation == "attack1" and mob_hp.health > 0:
			Global.combo_c += 1
			if Global.combo_c == 3:
				Global.gold += 30
				Global.combo_a = false
		mob_hp.call_deferred("take_damage",damage)
func _on_animated_sprite_2d_frame_changed() -> void:
	if anim.animation == "attack" and anim.frame == 5 or anim.animation == "attack1" and anim.frame == 3:
		$atack_direction/damage_mobs/HitBox.monitoring = true
	else:
		$atack_direction/damage_mobs/HitBox.monitoring = false


func _on_damage_recevied(enemy_damage):
	if stats.health <= 0:
		return
	var blocked  = is_block and stats.stamina_conc(stats.block_c)
	if blocked:
		enemy_damage /= 2
		if Global.block_a:
			Global.block += 1
			if Global.block == 5:
				Global.gold += 25
				Global.block_a = false
	stats.health -= enemy_damage
	if stats.health < 0:
		stats.health = 0
	health_changed.emit(stats.health)
	if stats.health == 0:
		set_physics_process(false)
		anim.play("death")
		await anim.animation_finished
		get_tree().change_scene_to_file("res://game_over.tscn")
	elif not blocked and not is_atacking and not hurt:
		hurt = true
		anim.play("damage")
		await anim.animation_finished
		hurt = false
