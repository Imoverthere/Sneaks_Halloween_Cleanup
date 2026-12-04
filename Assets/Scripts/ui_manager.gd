extends CanvasLayer


func _ready() -> void:
	update_coin_display()
	update_pumpkin_display()
	update_health_display()
	
	GameManager.gained_coins.connect(update_coin_display)
	GameManager.pumpkins_destroyed.connect(update_pumpkin_display)
	GameManager.health_changed.connect(update_health_display)
	GameManager.pause_menu = $PauseMenu
	GameManager.win_screen = $WinScreen
	GameManager.score_label = $WinScreen/Label

func _process(delta):
	if Input.is_action_just_pressed("pause"):
		GameManager.pause_play()
		get_tree().paused = GameManager.paused

func update_coin_display(total_coins: int = GameManager.total_coins) -> void:
	$CoinDisplay.text = str(total_coins)

func update_pumpkin_display() -> void:
	var remaining = get_tree().get_node_count_in_group("Destructible")
	$PumpkinDisplay.text = str(remaining)

func update_health_display(current_health: int = 2) -> void:
	if is_instance_valid(GameManager.player):
		current_health = GameManager.player.health
	$HealthDisplay.text = str(current_health)


func _on_resume_pressed() -> void:
	GameManager.resume()

func _on_restart_pressed() -> void:
	GameManager.restart()
	GameManager.resume()

func _on_world_map_pressed() -> void:
	GameManager.load_world()

func _on_quit_pressed() -> void:
	GameManager.quit()

func _on_continue_pressed() -> void:
	GameManager.load_world()
