extends Node

@onready var ScoreLabels = [$"Leaderboard/ScoreLabel1", $"Leaderboard/ScoreLabel2", $"Leaderboard/ScoreLabel3", $"Leaderboard/ScoreLabel4", $"Leaderboard/ScoreLabel5"]
@onready var NameLabels = [$"Leaderboard/NameLabel1", $"Leaderboard/NameLabel2", $"Leaderboard/NameLabel3", $"Leaderboard/NameLabel4", $"Leaderboard/NameLabel5"]
@onready var dict : Dictionary = SaveManager.load_game().duplicate(true)

var wave : int
var difficulty : float
const DIFF_MULTIPLIER : float = 1.2
var max_enemies : int
var lives : int
var player_name : String
var score : int

func _ready() -> void:
	get_tree().paused = true
	$MainMenu/StartButton.pressed.connect(go_to_name)
	$MainMenu/ExitButton.pressed.connect(quit_game)
	$MainMenu/LeaderboardButton.pressed.connect(go_to_leaderboard)
	$GameOver/Button.pressed.connect(new_game)
	$GameOver/MenuButton.pressed.connect(go_to_menu)
	$GameOver/ExitButton.pressed.connect(quit_game)
	$Leaderboard/Button.pressed.connect(go_to_menu)
	$NameSelector/Button.pressed.connect(new_game)
	$NameSelector.hide()
	$GameOver.hide()
	$Leaderboard.hide()
	$MainMenu.show()

func new_game():
	player_name = $NameSelector/LineEdit.text
	lives = 1
	wave = 1
	difficulty = 10
	$EnemySpawner/Timer.wait_time = 1
	$NameSelector.hide()
	reset()

func reset():
	max_enemies = int(difficulty)
	$Player.reset()
	get_tree().call_group("enemies", "queue_free")
	get_tree().call_group("bullets", "queue_free")
	get_tree().call_group("items", "queue_free")
	$Hud/LivesLabel.text = "X " + str(lives)
	$Hud/WaveLabel.text = "WAVE: " + str(wave)
	$Hud/EnemiesLabel.text = "X " + str(max_enemies)
	$GameOver.hide()
	get_tree().paused = true
	$RestartTimer.start()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if is_wave_completed():
		wave += 1
		difficulty *= DIFF_MULTIPLIER
		if $EnemySpawner/Timer.wait_time > 0.25:
			$EnemySpawner/Timer.wait_time -= 0.05
		get_tree().paused = true
		$WaveOverTimer.start()
		$NewWaveSound.play()

func quit_game():
	get_tree().quit()
	
func go_to_menu():
	$Leaderboard.hide()
	$GameOver.hide()
	$MainMenu.show()

func go_to_name():
	$NameSelector/LineEdit.text = ""
	$MainMenu.hide()
	$NameSelector.show()

func go_to_leaderboard():
	$MainMenu.hide()
	update_leaderboard()
	$Leaderboard.show()

func update_leaderboard():
	var p_name = dict["player_name"]
	var score_ls = dict["score"]
	for i in range(5):
		ScoreLabels[i].text = str(int(score_ls[i]))
		NameLabels[i].text = str(i+1) + ": " + p_name[i]

func add_score():
	for i in range(5):
		if wave - 1 > dict["score"][i]:
			var temp_sc_1 : int = wave - 1
			var temp_sc_2 : int
			var temp_nm_1 : String = player_name
			var temp_nm_2 : String
			for j in range(5 - i):
				temp_sc_2 = dict["score"][j + i]
				temp_nm_2 = dict["player_name"][j + i]
				dict["score"][j + i] = temp_sc_1
				dict["player_name"][j + i] = temp_nm_1
				temp_nm_1 = temp_nm_2
				temp_sc_1 = temp_sc_2
			break
	
func _on_enemy_spawner_hit_p() -> void:
	lives -= 1
	$Hud/LivesLabel.text = "X " + str(lives)
	get_tree().paused = true
	if lives <= 0:
		score = wave - 1
		add_score()
		SaveManager.save_game(dict)
		$GameOver/WavesSurvivedLabel.text = "WAVES SURVIVED: " + str(wave - 1)
		$GameOver.show()
	else:
		$WaveOverTimer.start()
	$PlayerDamageSound.play()

func _on_wave_over_timer_timeout() -> void:
	reset()

func _on_restart_timer_timeout() -> void:
	get_tree().paused = false

func is_wave_completed():
	var all_dead = true
	var enemies = get_tree().get_nodes_in_group("enemies")
	#check if all enemies are dead first
	if enemies.size() == max_enemies:
		for e in enemies:
			if e.alive:
				all_dead = false
		return all_dead
	else:
		return false

func _on_enemy_spawner_pick() -> void:
	$ItemPickupSound.play()
