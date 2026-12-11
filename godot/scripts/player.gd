extends CharacterBody3D

@export var move_speed: float = 7.0
@export var jump_velocity: float = 5.0
var joystick_vector := Vector2.ZERO
var coins := 0
var speed_points := 0
var eggs := 0
var robots: Array[String] = []

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    if joystick_vector.length() > 0.12:
        input_vec = joystick_vector
    var direction := Vector3(input_vec.x, 0, input_vec.y)
    if direction.length() > 1.0:
        direction = direction.normalized()
    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    if direction.length() > 0.05:
        look_at(global_position + Vector3(direction.x, 0, direction.z), Vector3.UP)
    if Input.is_action_just_pressed("ui_accept") and is_on_floor():
        velocity.y = jump_velocity
    move_and_slide()
