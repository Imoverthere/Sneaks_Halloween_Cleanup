extends Node
class_name RunTimeLevel

@onready var level_name: String = str(name)


var max_score = 0
var max_coins = 0
var max_enemies = 0

func _ready():
	GameManager.coins = 0
	GameManager.score = 0
	GameManager.damage_taken = 0
	GameManager.enemies_beaten = 0
	GameManager.level_beaten.connect(beat_level)
	set_values()
	apply_camera_bounds()

func apply_camera_bounds():
	LevelData.generate_level(level_name)
	var bounds: Rect2i = LevelData.level_dic[level_name]["camera_bounds"]
	
	# Finds the Player node in the level and gets its Camera2D child
	var player = find_child("Player", true, false)
	if player == null:
		player = get_tree().get_first_node_in_group("Player")
		
	if player:
		var camera: Camera2D = player.find_child("Camera2D", true, false)
		if camera:
			camera.limit_left = bounds.position.x
			camera.limit_top = bounds.position.y
			camera.limit_right = bounds.end.x
			camera.limit_bottom = bounds.end.y
			camera.reset_smoothing()
			print("Camera bounds set for ", level_name, ": ", bounds)
		else:
			print("Warning: Camera2D not found on Player")
	else:
		print("Warning: Player node not found in ", level_name)

func set_values():
	for node in find_children("*", "", true, false):
		if node is Coin:
			if node.score != null:
				max_score += node.score
			if node.coins != null:
				max_coins += node.coins
		if node is Knight or node is Pumpkin:
			if node.score != null:
				max_score += node.score
			else:
				print("Warning: Node has null score: ", node.name)
		if node is Knight:
			max_enemies += 1
		if "Knight" in node.name or "Enemy" in node.name:
			print("Found enemy node: ", node.name, " | Script: ", node.get_script(), " | Is Knight: ", node is Knight)

func beat_level():
	LevelData.generate_level(LevelData.level_dic[level_name]["unlocks"])
	LevelData.level_dic[LevelData.level_dic[level_name]["unlocks"]]["unlocked"] = true

	LevelData.update_level(level_name, GameManager.score, max_score, GameManager.coins, max_coins, GameManager.enemies_beaten, max_enemies, GameManager.damage_taken, true)
