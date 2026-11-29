extends Node2D
signal no_health()
signal damage_recevied()
@onready var health_bar =  $health_bar
@onready var damage_text = $damagetext
var damage_p : Tween
var player_dmg
var health = 100:
	set (value):
		health = value 
		health_bar.value = health
		if health <= 0:
			health_bar.visible = false
		else:
			health_bar.visible = true
		
func _ready() -> void:
	Xz.connect("player_atack_1" , Callable(self, "_on_damage_recevied"))
	health_bar.max_value = health
	health_bar.visible = false
	damage_text.hide()
	 
func _on_damage_recevied(player_damage):
	player_dmg = player_damage
	print("signal" , player_dmg)
func take_damage(damage: int) -> void:
	if health <= 0:
		return
	player_dmg = damage
	health -= player_dmg
	print("skeleton hp" , health)
	damage_text.text = str(player_dmg)
	damage_text.show()
	
	if damage_p and damage_p.is_running():
		damage_p.kill()
	
	damage_p = create_tween()
	damage_p.tween_interval(1)
	damage_p.tween_callback(damage_text.hide)
	if health <= 0:
		emit_signal("no_health")
	else:
		emit_signal("damage_recevied")
		
	
	
func _on_hurt_box_area_entered(area: Area2D) -> void:
	pass
