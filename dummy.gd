extends Node2D

@export var min_velocity := 150
@onready var thump_sound : AudioStreamWAV = preload("res://thump.wav")
@export var parts: Array[RigidBody2D]

func _ready():
	for part in parts:
		part.body_entered.connect(func(body):
			body_enter(body, part.linear_velocity)
		)

func body_enter(body: Node, velocity_on_hit: Vector2) -> void:
	if body is RigidBody2D: return
	var total_velocity = velocity_on_hit.length()
	if total_velocity < min_velocity:
		return
	print("Hit with velocity: ", total_velocity)
	
	var thump = AudioStreamPlayer.new()
	thump.stream = thump_sound
	add_child(thump)

	thump.pitch_scale = randf_range(0.8, 1.2)
	var t = clamp(total_velocity / 1000.0, 0.0, 1.0)
	thump.volume_db = lerp(-8.0, 15.0, t)
	thump.play()
