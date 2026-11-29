extends Node2D


enum {
	MORNING,
	DAY,
	EVENING,
	NIGHTw
}
var day_count : int
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.gold = 0
	light.enabled = true
	day_count = 1
	set_day_text()
	moning_state()
	day_text_1()

var state = DAY
@onready var light = $DirectionalLight2D
@onready var day_text = $CanvasLayer/day_text
@onready var animplayer = $CanvasLayer/AnimationPlayer
@onready var player = $Player/player
var skeleton = preload("res://skeleton_2.tscn")
			
func moning_state() -> Tween:
	var tween = get_tree().create_tween()
	tween.tween_property(light,"energy",0.2,20)
	return tween
func evening_state():
	var tween = get_tree().create_tween()
	tween.tween_property(light,"energy",0.95,20)

func _on_day_night_timeout() -> void:
	match state:
		MORNING:
			await moning_state().finished
			day_count += 1
			set_day_text()
			day_text_1()
		EVENING:
			evening_state()
	if state < 3:
		state += 1
		if state == NIGHTw:
			for i in range(randi_range(day_count,day_count+2)):
				skeleton_spawn()
			
	else:
		state = MORNING
		
		
func day_text_1():
	animplayer.play("daytext")
	await get_tree().create_timer(3).timeout
	animplayer.play("day_text_delete")
	
func set_day_text():
	day_text.text = "DAY" + str(day_count)


func _on_spawner_timeout() -> void:
	skeleton_spawn()


func skeleton_spawn():
	var skeleton_2 = skeleton.instantiate()
	skeleton_2.position = Vector2 (randi_range(-500,-200),560)
	$mobs.add_child(skeleton_2)


func _on_save_pressed() -> void:
	pass # Replace with function body.
