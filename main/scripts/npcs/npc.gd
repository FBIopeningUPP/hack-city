class_name NPC
extends CharacterBody3D

@export var npc_name: String = "Citizen"
@export var walk_speed: float = 2.0
@export var wander_radius: float = 6.0
@export var min_wait: float = 1.5
@export var max_wait: float = 4.0
@export var anim_player: AnimationPlayer

@export_group("Sidewalk Path")
@export var waypoints: Array[NodePath] = []
@export var loop_path: bool = true

@export_group("Animations")
@export var walk_clip_speed: float = 2
@export var talk_anim: StringName = &"interact-right"

@export_group("Dialogue")
@export var lines: Array[String] = [
	"Welcome to TOWN!",
	"Nice weather today.",
	"Have you checked out downtown?",
	"Cool ride!"
]
@export var speech_duration: float = 2.5

@onready var visuals: Node3D = $Visuals
@onready var talk_interact: Interactable = $TalkInteract
@onready var speech_bubble: Label3D = $SpeechBubble

var _home_pos: Vector3
var _target_pos: Vector3
var _wait_timer: float = 0.0
var _is_waiting: bool = true
var _stuck_timer: float = 0.0
var _last_pos: Vector3
var _speech_timer: float = 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _waypoint_index: int = 0
var _waypoint_dir: int = 1
var _one_shot_active: bool = false

func _ready() -> void:
	_home_pos = global_position
	_target_pos = global_position
	_last_pos = global_position
	_wait_timer = randf_range(0.5, 2.0)

	talk_interact.interacted.connect(_on_talked)

	if speech_bubble:
		speech_bubble.visible = false
		
	if not anim_player:
		anim_player = visuals.find_child("AnimationPlayer", true, false) as AnimationPlayer

	if anim_player:
		for clip in [&"idle", &"walk"]:
			if anim_player.has_animation(clip):
				anim_player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
		_play_anim(&"idle")
		anim_player.animation_finished.connect(_on_anim_finished)


func _process(delta: float) -> void:
	if _speech_timer > 0.0:
		_speech_timer -= delta
		if _speech_timer <= 0.0 and speech_bubble:
			speech_bubble.visible = false


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0

	if _is_waiting:
		velocity.x = 0.0
		velocity.z = 0.0
		_wait_timer -= delta
		if _wait_timer <= 0.0:
			_pick_next_spot()
	else:
		var to_target := _target_pos - global_position
		to_target.y = 0.0

		if to_target.length() < 0.35:
			_is_waiting = true
			_wait_timer = randf_range(min_wait, max_wait)
			_play_anim(&"idle")
			
			if anim_player:
				anim_player.speed_scale = 1.0
		else:
			var dir := to_target.normalized()
			velocity.x = dir.x * walk_speed
			velocity.z = dir.z * walk_speed
			var angle := atan2(-dir.x, -dir.z)
			visuals.rotation.y = lerp_angle(visuals.rotation.y, angle, 8.0 * delta)
			_play_anim(&"walk")
			
			if anim_player:
				anim_player.speed_scale = clampf(walk_speed / walk_clip_speed, 0.5, 1.5)
			
			if global_position.distance_squared_to(_last_pos) < 0.002:
				_stuck_timer += delta
				if _stuck_timer > 1.0:
					_stuck_timer = 0.0
					_pick_next_spot()
			else:
				_stuck_timer = 0.0

	_last_pos = global_position
	move_and_slide()
	
	if not(_one_shot_active):
		var flat_speed := Vector2(velocity.x, velocity.z).length()
		if flat_speed > 0.15:
			_play_anim(&"walk")
			if anim_player:
				anim_player.speed_scale = clampf(flat_speed / walk_clip_speed, 0.6, 1.5)
		else:
			_play_anim(&"idle")
			if anim_player:
				anim_player.speed_scale = 1.0

func _pick_next_spot() -> void:
	if waypoints.size() > 0:
		var node := get_node_or_null(waypoints[_waypoint_index]) as Node3D
		if node:
			_target_pos = node.global_position
			_is_waiting = false
			
			if loop_path:
				_waypoint_index = (_waypoint_index + 1) % waypoints.size()
			else:
				_waypoint_index += _waypoint_dir
				if _waypoint_index >= waypoints.size() or _waypoint_index < 0:
					_waypoint_dir *= -1
					_waypoint_index = clampi(_waypoint_index + _waypoint_dir * 2, 0, waypoints.size() - 1)
			return
	
	var offset := Vector3(
		randf_range(-wander_radius, wander_radius),
		0.0,
		randf_range(-wander_radius, wander_radius)
	)
	_target_pos = _home_pos + offset
	_is_waiting = false


func _on_talked(by: Node3D) -> void:
	_is_waiting = true
	_wait_timer = speech_duration + 0.5
	_play_anim(&"idle")
	if anim_player and anim_player.has_animation(talk_anim):
		_one_shot_active = true
		anim_player.speed_scale = 1.0
		anim_player.get_animation(talk_anim).loop_mode = Animation.LOOP_NONE
		anim_player.play(talk_anim, 0.1)

	var look_dir := by.global_position - global_position
	look_dir.y = 0.0
	if look_dir.length() > 0.01:
		visuals.rotation.y = atan2(-look_dir.x, -look_dir.z)

	if speech_bubble and lines.size() > 0:
		speech_bubble.text = lines[randi() % lines.size()]
		speech_bubble.visible = true
		_speech_timer = speech_duration

func _play_anim(clip: StringName) -> void:
	if anim_player and anim_player.has_animation(clip) and anim_player.current_animation != clip:
		anim_player.play(clip, 0.15)

func _on_anim_finished(clip: StringName) -> void:
	if _one_shot_active and clip == talk_anim:
		_one_shot_active = false
		_play_anim(&"idle")
