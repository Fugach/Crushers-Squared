extends Control

@onready var Percent: Label = $Bg/Percent
@onready var Progress: TextureProgressBar = $Bg/Progress
@onready var Blip: AudioStreamPlayer2D = $Blip
@onready var Bg: AnimatedSprite2D = $Bg
@onready var DisplayTimer: Timer = $Display_timer
@onready var Cooldown: Timer = $Cooldown

var volume : float
var target_y : float = 0.0
@onready var hidden_y : float = -50
@onready var shown_y : float = 35

func _ready() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), GlobalConfig.get_value("audio", "Master_volume_db"))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), GlobalConfig.get_value("audio", "Music_volume_db"))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Sound"), GlobalConfig.get_value("audio", "Sound_volume_db"))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Atmosphere"), GlobalConfig.get_value("audio", "Atmosphere_volume_db"))
	Bg.play("default")
	position.y = hidden_y
	target_y = hidden_y
	update()

func update() -> void:
	volume = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master"))
	Blip.pitch_scale = 1.0 + volume * 0.01
	Percent.text = str(clampi(int((volume + 25) / 50 * 100), 0, 100)) + ' %'
	Progress.value = (volume + 25) / 50 * 100
	
	GlobalConfig.save_audio(
		volume,
		AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")),
		AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Sound")),
		AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Atmosphere"))
	)

func _process(_delta: float) -> void:
	position.y = lerp(
		position.y,
		target_y,
		0.1
	)
	modulate.a = (position.y - hidden_y) / 85

func _input(event: InputEvent) -> void:
	if Input.is_action_pressed('vol_up') or Input.is_action_pressed('vol_down') and Cooldown.is_stopped():
		if Input.is_action_pressed('vol_down'):
			AudioServer.set_bus_volume_db(
				AudioServer.get_bus_index("Master"),
				max(volume - 1, -26.0) if volume > -26.0 else -80.0)
		else:
			AudioServer.set_bus_volume_db(
				AudioServer.get_bus_index("Master"),
				min(volume + 1, 25) if volume > -26.0 else -25)
		target_y = shown_y
		Blip.play()
		update()
		Cooldown.start()
		DisplayTimer.start()

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "show":
		$display_timer.start()


func _on_display_timer_timeout() -> void:
	target_y = hidden_y
	GlobalConfig.save_audio(
		volume,
		AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")),
		AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Sound")),
		AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Atmosphere"))
	)
