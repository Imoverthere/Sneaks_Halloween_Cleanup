extends CharacterBody2D
class_name PlayerController

signal health_changed(new_health: int)

@export var speed = 10.0
@export var acceleration: float = 600
@export var jump_power = 10.0
@export var friction: float = 800
@export var attacking = false
@export var double_jump : bool = false

var speed_mult = 30.0
var jump_mult = -30.0
var direction = 0
var max_health = 2
var health = 0
var can_take_damage = true
var jumps_done = 0

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("Attack"):
		attack()

func _ready():
	GameManager.damage_taken = 0
	health = max_health
	GameManager.player = self
	health_changed.emit(health)
	

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if  is_on_floor():
		jumps_done = 0
	if Input.is_action_just_pressed("jump"):
		var max_jumps = 2 if GameManager.can_double_jump else 1
		if jumps_done < max_jumps:
			velocity.y = jump_power * jump_mult
			jumps_done += 1

	# Get the input direction and handle the movement/deceleration.
	direction = Input.get_axis("move left", "move right")
	
#	Puts the hitbox of the hammer on the side where the player is facing
	if direction == -1:
		$PlayerAnimator/Sprite2D/SwordHit.scale.x = abs($Area2D.scale.x) * -1
	elif direction == 1:
		$PlayerAnimator/Sprite2D/SwordHit.scale.x = abs($Area2D.scale.x)
	
	# Target velocity based on input
	var target_speed: float = direction * speed * speed_mult
	
	if direction:
		velocity.x = move_toward(velocity.x, target_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, friction * delta)

	move_and_slide()
	
	if position.y >= 600:
		die()

func attack():
	attacking = true
	$PlayerAnimator.animation_player.play("Attack")
	
	var overlapping_objects = $PlayerAnimator/Sprite2D/SwordHit.get_overlapping_areas()
	print("Overlapping areas: ", overlapping_objects)
	
	for area in overlapping_objects:
		var parent = area.get_parent()
		print("Area: ", area.name, " | Parent: ", parent.name, " | Has die: ", parent.has_method("die"))
		
		if parent.has_method("die"):
			parent.die()

	
	attacking = true
	$PlayerAnimator.animation_player.play("Attack")

func take_damage(damage_amount : int):
	
	if can_take_damage:
		iframes()
		GameManager.damage_taken += 1
		health -= damage_amount
		health_changed.emit(health)
	if health <= 0:
		die()
		
func iframes():
	can_take_damage = false
	if has_node("PlayerAnimator"):
		$PlayerAnimator.flash_iframes(1.0)
	await get_tree().create_timer(1).timeout
	can_take_damage = true

func die():
	GameManager.respawn_player()
	health_changed.emit(health)
	
func _input(event):
	if event.is_action_pressed("down") && is_on_floor():
		position.y += 3

func _on_sword_hit_area_entered(area: Area2D) -> void:
	if area.is_in_group("hurtbox"):
		area.take_damage()
	elif area.is_in_group("unlockable"):
		area.try_unlock()
		
