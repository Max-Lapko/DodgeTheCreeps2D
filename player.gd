extends Area2D

signal hit(lives_left: int)
signal death

@export var speed = 400 # How fast the player will move (pixels/sec)
var player_health: int = 5
const i_frames = 2 # Invulnerability (seconds)
var current_i_frames: float
var screen_size # Size of the game window

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var velocity = Vector2.ZERO # The player's movement vector.
	
	if Input.is_action_pressed("move_right"):
		velocity.x += 1
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
	if Input.is_action_pressed("move_up"):
		velocity.y -= 1
	if Input.is_action_pressed("move_down"):
		velocity.y += 1
	
	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		$AnimatedSprite2D.play()
	else: 
		$AnimatedSprite2D.stop()
	
	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_size)
	
	if velocity.x != 0 and velocity.y == 0:
		$AnimatedSprite2D.animation = "walk"
		$AnimatedSprite2D.flip_v = false
		$AnimatedSprite2D.flip_h = velocity.x < 0
	if velocity.y != 0 and velocity.x == 0:
		$AnimatedSprite2D.animation = "up"
		$AnimatedSprite2D.flip_v = velocity.y > 0
	if velocity.x != 0 and velocity.y != 0:
		$AnimatedSprite2D.animation = "diagonal"
		$AnimatedSprite2D.flip_h = velocity.x < 0
		$AnimatedSprite2D.flip_v = velocity.y > 0

func start(pos, lives):
	position = pos
	player_health = lives
	show()
	$CollisionShape2D.disabled = false

func _on_body_entered(_body: Node2D) -> void:
	player_health -= 1
	hit.emit(player_health)
	
	if player_health <= 0:
		hide() # Player disappears after being hit.
		death.emit()
		$CollisionShape2D.set_deferred("disabled", true)
	else:
		current_i_frames = i_frames
		$CollisionShape2D.set_deferred("disabled", true)
		$InvulnerabilityTimer.start()

func _on_invulnerability_timer_timeout() -> void:
	current_i_frames -= $InvulnerabilityTimer.wait_time
	if current_i_frames >= 0:
		$AnimatedSprite2D.visible = !$AnimatedSprite2D.visible
		$InvulnerabilityTimer.start()
	else:
		$AnimatedSprite2D.visible = true
		$CollisionShape2D.set_deferred("disabled", false)
