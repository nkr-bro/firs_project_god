extends Node2D

enum {
	MORNING,
	DAY,
	EVENING,
	NIGHT
}
var r = preload("res://relic.tscn")
var c_r: Node2D
var skeleton1_spawn = preload("res://skeleton_2.tscn")
var state = DAY
var day_count = 1
var on_magazin = false
var met = preload("res://met.tscn")
@onready var  day_text = $CanvasLayer/day_text
@onready var light = $DirectionalLight2D
@onready var animations = $CanvasLayer/AnimationPlayer
@onready var player = $Player/player
func _on_day_night_timeout():
	match state:
		DAY:
			state = EVENING
		EVENING:
			state = NIGHT
			if not is_instance_valid(c_r):
				var ma = $SpawnPoints.get_children().pick_random()
				c_r = r.instantiate()
				c_r.connect("picked_up",relic_on)
				add_child(c_r)
				c_r.global_position = ma.global_position
			for i in range((day_count + 3)+randi_range(3,30)):
				spawn_skelet(i)
			var tween = create_tween()
			tween.tween_property(light,"energy",0.95,2)
		NIGHT:
			day_count += 1
			state = MORNING
			set_day_text()
			var tween = create_tween()
			tween.tween_property(light,"energy",0.2,2)
		MORNING:
			state = DAY
	

func set_day_text():
	Global.day_r = day_count
	day_text.text = "DAY " + str(day_count)
	animations.play("daytext")
	await get_tree().create_timer(3).timeout
	animations.play("day_text_delete")


func skeleton_spawn(index:int):
	var enemy = skeleton1_spawn.instantiate()
	enemy.player = player
	enemy.position = Vector2(-300-index*45,560)
	$mobs.add_child(enemy)


func _ready() -> void:
	$CharacterBody2D.player = player
	Global.kils_r = 0
	Global.rel_r = 0
	Xz.enemy_died.connect(on_enemy_lol)
	light.enabled = true
	light.energy = 0.2
	set_day_text()


func _process(delta: float) -> void:
	if on_magazin and Global.h_relic:
		Global.gold += 60
		Global.rel_r += 1
		Global.h_relic = false
		print(Global.rel_r)
		if is_instance_valid(c_r):
			c_r.queue_free()
	if Input.is_action_just_pressed("magazin") and on_magazin:
		$shop2/Control.show()
		get_tree().paused = true
	if Input.is_action_just_pressed("snar") and Global.gold >= 40:
		var paid = false
		for i in $mobs.get_children():
			if i is CharacterBody2D:
				var hp = i.get_node_or_null("mob_health")
				if hp == null or hp.health<=0:
					continue
				if not paid:
					Global.gold -= 40
					paid = true
				var met1 = met.instantiate()
				add_child(met1)
				met1.global_position = i.global_position + Vector2(0,-300)
				var fal = met1.create_tween()
				fal.tween_property(met1,"global_position",i.global_position,0.4)
				fal.tween_callback(xz_yes.bind(i,met1))

func _physics_process(delta: float) -> void:
	pass

func xz_yes(enemy,met1):
	if is_instance_valid(enemy):
		var hp = enemy.get_node_or_null("mob_health")
		if hp and hp.health > 0:
			hp.take_damage(hp.health)
	met1.queue_free()
		
func _on_on_magain_body_entered(body: Node2D) -> void:
	if body == player:
		on_magazin = true


func _on_on_magain_body_exited(body: Node2D) -> void:
	if body == player:
		on_magazin = false
	
		
		
		
func spawn_skelet(_index:int) -> void:
	var spa =$SpawnPoints .get_children().pick_random()
	var enemy = skeleton1_spawn.instantiate()
	enemy.player = player
	$mobs.add_child(enemy)
	enemy.global_position = spa.global_position
func relic_on() -> void:
	for i in range(6):
		spawn_skelet(i)
func on_enemy_lol(_pos_e: Vector2) -> void:
	Global.kils_r += 1
	print(Global.kils_r)
	
	
	
