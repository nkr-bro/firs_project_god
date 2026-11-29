extends CanvasLayer

@onready var health_bar = $healthbar
@onready var stamina_bar = $Stamina
@onready var health_t = $"../healthtext"
var combo_c = 15
var xhash := false
var attack_c = 10
var block_c = 10
var run_c = 5
var max_health = 100
var stamina := 50.0
var is_running := false
var health:
	set(value):
		health = value
		health_bar.value = health 

func _ready() -> void:
	health = max_health
	health_bar.max_value = health
	health_bar.value = health
	health_t.hide()
	

func _process(delta):
	if is_running:
		stamina = maxf(0,stamina - run_c * delta)
	else:
		stamina = minf(100,stamina + 5 * delta)
		
	stamina_bar.value = stamina
	
	if stamina <= 0:
		xhash = true
	elif stamina >= 10:
		xhash = false
		

func stamina_conc(cost: float) -> bool:
	if stamina < cost:
		return false
	stamina -= cost
	return true


func _on_health_timeout() -> void:
	if health <=  0 or health >= max_health:
		return
	health += 1
	health_t.text = "+1 HP"
	health_t.show()
	await get_tree().create_timer(1).timeout
	health_t.hide()
