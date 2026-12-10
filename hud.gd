extends CanvasLayer

signal start_game()
signal difficulty_updated(difficulty: String)

const best_score_string = "Best score: {best_score}"
const difficulty_options: Dictionary = {
	"Easy": "Easy: You have 5 lives till you lose. Enemies do not shoot projectiles",
	"Standart": "Standart: You have only one life. Enemies do not shoot projectiles",
	"Ultranighmare": "Ultranighmare: You have only one life. Enemies shoot projectiles"
}
var current_difficulty_option = "Easy"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func show_message(text):
	$Message.text = text
	$Message.show()
	$MessageTimer.start()

func show_game_over():
	show_message("Game Over")
	await $MessageTimer.timeout
	
	$Message.text = "Dodge the Creeps!"
	$Message.show()
	$BestScoreLabel.show()
	$DifficultyLabel.show()
	$DifficultyDescriptionLabel.show()
	$DifficultyOptions.show()
	await get_tree().create_timer(1.0).timeout
	$StartButton.show()

func update_score(score):
	$ScoreLabel.text = str(score)

func update_best_score(best_score):
	$BestScoreLabel.text = best_score_string.format({"best_score": str(best_score)})

func update_difficulty(difficulty):
	current_difficulty_option = difficulty
	for i in range($DifficultyOptions.item_count):
		if $DifficultyOptions.get_item_text(i) == difficulty:
			$DifficultyOptions.select(i)

func update_player_lives(lives):
	$PlayerLivesLabel.text = str(lives)

func toggle_player_lives(lives_visible: bool):
	$HeartSprite.visible = lives_visible
	$PlayerLivesLabel.visible = lives_visible

func _on_start_button_pressed() -> void:
	$StartButton.hide()
	$BestScoreLabel.hide()
	$DifficultyLabel.hide()
	$DifficultyDescriptionLabel.hide()
	$DifficultyOptions.hide()
	start_game.emit()

func _on_message_timer_timeout() -> void:
	$Message.hide()
	$BestScoreLabel.hide()
	$DifficultyLabel.hide()
	$DifficultyDescriptionLabel.hide()
	$DifficultyOptions.hide()

func _on_difficulty_options_item_selected(index: int) -> void:
	current_difficulty_option = $DifficultyOptions.get_item_text(index)
	$DifficultyDescriptionLabel.text = difficulty_options[current_difficulty_option]
	difficulty_updated.emit(current_difficulty_option)
