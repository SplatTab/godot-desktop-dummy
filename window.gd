extends Node2D

@onready var window = get_window()
@export var drag_force := 65.0
@export var damping_strength := 5.0
@export var throw_multiplier := 0.03
@export var anchor_body: RigidBody2D

var grabbed_body: RigidBody2D
var mouse_velocity := Vector2.ZERO
@onready var last_mouse_pos := get_global_mouse_position()

@onready var left_wall: StaticBody2D = $LeftWall
@onready var right_wall: StaticBody2D = $RightWall
@onready var top_wall: StaticBody2D = $TopWall
@onready var bottom_wall: StaticBody2D = $BottomWall

func update_desktop_walls():
	var screen = DisplayServer.screen_get_usable_rect()

	left_wall.position = Vector2(screen.position.x, screen.size.y / 2)

	right_wall.position = Vector2(screen.end.x, screen.size.y / 2)

	top_wall.position = Vector2(screen.size.x / 2, screen.position.y)

	bottom_wall.position = Vector2(screen.size.x / 2, screen.end.y)

func _ready():
	update_desktop_walls()

func _process(delta):
	var mouse_pos = get_global_mouse_position()

	if delta > 0:
		mouse_velocity = (mouse_pos - last_mouse_pos) / delta

	last_mouse_pos = mouse_pos

	window.position = anchor_body.global_position - Vector2(window.size.x, window.size.y) / 2

func _physics_process(delta):
	if grabbed_body:
		var target = get_global_mouse_position()
		var offset = target - grabbed_body.global_position

		var force = (
			offset * drag_force
			- grabbed_body.linear_velocity * damping_strength
		)
		grabbed_body.apply_impulse(force * delta)

func get_body_under_mouse() -> RigidBody2D:
	var space = get_viewport().world_2d.direct_space_state

	var query = PhysicsPointQueryParameters2D.new()
	query.position = get_global_mouse_position()
	query.collide_with_bodies = true

	var result = space.intersect_point(query)

	for hit in result:
		if hit.collider is RigidBody2D:
			return hit.collider

	return null

func _unhandled_input(event: InputEvent):

	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_LEFT:

			if event.pressed:
				grabbed_body = get_body_under_mouse()
			else:
				if grabbed_body:
					grabbed_body.apply_impulse(mouse_velocity * throw_multiplier)

				grabbed_body = null
