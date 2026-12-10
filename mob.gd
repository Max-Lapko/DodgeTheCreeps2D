extends RigidBody2D

@export var projectile_scene: PackedScene
var shoot_projectile: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var mob_types = Array($AnimatedSprite2D.sprite_frames.get_animation_names())
	$AnimatedSprite2D.animation = mob_types.pick_random()
	$AnimatedSprite2D.play()
	if shoot_projectile:
		$ProjectileTimer.start()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func update_shoot_projectile(should_shoot: bool) -> void:
	shoot_projectile = should_shoot

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func _on_projectile_timer_timeout() -> void:
	if not projectile_scene:
		return
	
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not player:
		return
	
	var projectile = projectile_scene.instantiate()
	projectile.global_position = global_position
	
	var dir := global_position.direction_to(player.global_position)
	projectile.rotation = dir.angle()
	
	var vel = Vector2(randf_range(projectile.speed - 50.0, projectile.speed + 50.0), 0.0)
	projectile.linear_velocity = vel.rotated(dir.angle())
	
	get_parent().add_child(projectile)
