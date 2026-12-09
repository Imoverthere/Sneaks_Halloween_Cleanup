extends Node

const DEFAULT_CAMERA_BOUNDS := Rect2i(0, 0, 700, 170) # left, top, width, height

const LEVEL_BOUNDS := {
	"Level1": Rect2i(0, -170, 660, 170),
	"Level2": Rect2i(-162, -190, 655, 200),
	"Level3": Rect2i(0, -190, 1500, 650),
	"Level4": Rect2i(0, -700, 1190, 725), 

	"Level5": Rect2i(50, -300, 1190, 700)
}


var level_dic = {
	"Level1" : {
		"unlocked" : true,
		"score" : 0,
		"max_score" : 0,
		"coins" : 0,
		"max_coins" : 0,
		"damage_taken" : 0,
		"enemies_beaten" : 0,
		"max_enemies_beaten" : 0,
		"unlocks" : "Level2",
		"beaten" : false,
		"camera_bounds" : LEVEL_BOUNDS["Level1"]
	}
}

func generate_level(level):
	if level not in level_dic:
		level_dic[level] = {
			"unlocked" : false,
			"score" : 0,
			"max_score" : 0,
			"coins" : 0,
			"max_coins" : 0,
			"enemies_beaten" : 0,
			"max_enemies_beaten" : 0,
			"damage_taken" : 0,
			"unlocks" : generate_level_number(level),
			"beaten" : false,
			"camera_bounds" : LEVEL_BOUNDS.get(level, DEFAULT_CAMERA_BOUNDS)
		}

func generate_level_number(level):
	var level_number = ""
	for character in level:
		if character.is_valid_int():
			level_number += character
	level_number = int(level_number) + 1
	return "Level" + str(level_number)

func update_level(level, score, max_score, coins, max_coins, enemies_beaten, max_enemies_beaten, damage_taken, beaten):
	level_dic[level]["score"] = score
	level_dic[level]["max_score"] = max_score
	level_dic[level]["coins"] = coins
	level_dic[level]["max_coins"] = max_coins
	level_dic[level]["enemies_beaten"] = enemies_beaten
	level_dic[level]["max_enemies_beaten"] = max_enemies_beaten
	level_dic[level]["damage_taken"] = damage_taken
	level_dic[level]["beaten"] = beaten
	print(level_dic)

func set_level_bounds(level: String, bounds: Rect2i) -> void:
	if level in level_dic:
		level_dic[level]["camera_bounds"] = bounds
