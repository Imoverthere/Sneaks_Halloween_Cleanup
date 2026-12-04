extends Node2D
class_name Pumpkin

@export var score: int = 50

func die():
	if score != null:
		GameManager.score += score
	remove_from_group("Destructible")
	
	GameManager.pumpkins_destroyed.emit()
	
	var goal = get_tree().get_first_node_in_group("goal")
	if goal and goal.has_method("check_pumpkins"):
		goal.check_pumpkins()
		
	queue_free()
