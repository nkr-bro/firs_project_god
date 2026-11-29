extends ParallaxBackground

func _process(delta:float) -> void:
	$".".scroll_offset.x -= 30 * delta
	
  
