extends Node

@export var mob_scene: PackedScene
const SAVE_PATH = "user://savedata.json"
var save_data: Dictionary = {
	"difficulty": "Easy",
	"best_score": {
		"Easy": 0,
		"Standart": 0,
		"Ultranighmare": 0
	}
}
var score: int
const difficulty_options: Dictionary = {
	"Easy": {"lives": 5, "enemy_projectiles": false},
	"Standart": {"lives": 1, "enemy_projectiles": false},
	"Ultranighmare": {"lives": 1, "enemy_projectiles": true}
}
var current_difficulty

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_save_data()
	current_difficulty = save_data["difficulty"]
	var best_score: int = save_data["best_score"][current_difficulty]
	$HUD.update_difficulty(current_difficulty)
	$HUD.update_best_score(best_score)
	$HUD.toggle_player_lives(false)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func new_game():
	score = 0
	get_tree().call_group("mobs", "queue_free")
	get_tree().call_group("projectiles", "queue_free")
	$HUD.update_score(score)
	$HUD.show_message("Get Ready")
	
	var playerLives: int = difficulty_options[current_difficulty]["lives"]
	$Player.start($StartPosition.position, playerLives)
	
	$HUD.update_player_lives(playerLives)
	$HUD.toggle_player_lives(true)
	
	$StartTimer.start()
	$DeathSound.stop()
	$BGM.play()

func game_over() -> void:
	$ScoreTimer.stop()
	
	save_data["difficulty"] = current_difficulty
	var best_score: int = save_data.get("best_score").get(current_difficulty)
	if score > best_score:
		save_data["best_score"][current_difficulty] = score
		$HUD.update_best_score(score)
	
	update_save_data()
	$MobTimer.stop()
	$HUD.toggle_player_lives(false)
	$HUD.show_game_over()
	$BGM.stop()
	$DeathSound.play()

func update_difficulty(difficulty: String):
	current_difficulty = difficulty
	save_data["difficulty"] = difficulty
	var best_score: int = save_data["best_score"][current_difficulty]
	$HUD.update_best_score(best_score)
	update_save_data()

func _on_mob_timer_timeout() -> void:
	var mob = mob_scene.instantiate()
	mob.update_shoot_projectile(difficulty_options[current_difficulty]["enemy_projectiles"])
	
	var mob_spawn_location = $MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()
	mob.position = mob_spawn_location.position
	
	var direction = mob_spawn_location.rotation + PI / 2
	direction += randf_range(-PI / 4, PI / 4)
	mob.rotation = direction
	
	var velocity = Vector2(randf_range(150.0, 250.0), 0.0)
	mob.linear_velocity = velocity.rotated(direction)
	
	add_child(mob)

func _on_score_timer_timeout() -> void:
	score += 1
	$HUD.update_score(score)

func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()

func load_save_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return #No save file yet
	
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json_string := file.get_as_text()
		var parsed_data = JSON.parse_string(json_string)
		
		if parsed_data is Dictionary:
			save_data.merge(parsed_data, true)

func update_save_data() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))

func _on_player_hit(lives_left: int) -> void:
	$HUD.update_player_lives(lives_left)
