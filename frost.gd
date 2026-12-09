extends Area2D

var direction := 1
var speed := 500
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().create_timer(2.0,false).timeout
	queue_free()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position.x += direction * speed * delta


func _on_area_entered(area: Area2D) -> void:
	if is_queued_for_deletion():
		return
	var mob_hp = area.get_node_or_null("../../../mob_health")
	if mob_hp and mob_hp.health >0:
		var skelet = mob_hp.get_parent()
		skelet.time = 4.0 if Global.frost_free else 2
		mob_hp.call_deferred("take_damage",15)
		queue_free()
		
