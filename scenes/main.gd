extends Node

var wave : int
var difficulty : float
const DIFF_MULTIPLIER : float = 1.2
var max_enemies : int
var lives : int
var player_name : String
var score : int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$GameOver/Button.pressed.connect(new_game)
	new_game()

func new_game():
	var dict: Dictionary = SaveManager.load_game()
	player_name = dict["player_name"]
	score = dict["score"]
	$Hud/HighScoreLabel.text = "High Score: " + str(score)
	lives = 3
	wave = 1
	difficulty = 10
	$EnemySpawner/Timer.wait_time = 1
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

func _on_enemy_spawner_hit_p() -> void:
	lives -= 1
	$Hud/LivesLabel.text = "X " + str(lives)
	get_tree().paused = true
	if lives <= 0:
		score = wave - 1
		SaveManager.save_game({"player_name": player_name, "score": score})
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
