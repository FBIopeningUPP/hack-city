extends Node

@export var pool_size: int = 8
@export var sfx_volume_db: float = -6

var _players: Array[AudioStreamPlayer] = []
var _next_index: int = 0

func _ready() -> void:
	for i in pool_size:
		var p := AudioStreamPlayer.new()
		p.volume_db = sfx_volume_db
		add_child(p)
		_players.append(p)

func play_sfx(stream: AudioStream, pitch_jitter: float = 0.05) -> void:
	if not stream or _players.is_empty():
		return
	
	var p := _players[_next_index]
	_next_index = (_next_index + 1) % _players.size()
	
	p.stream = stream
	p.pitch_scale = randf_range(1 - pitch_jitter, 1 + pitch_jitter)
	p.play()
