extends CharacterBody3D

@export var move_speed := 6.0
@export var jump_velocity := 5.0
var gravity := 18.0
var pitch := 0.0
var touch_move := Vector2.ZERO
var jump_requested := false
var look_touch := -1
var last_touch := Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_view(event.relative)
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
            look_touch = event.index
            last_touch = event.position
        elif not event.pressed and event.index == look_touch:
            look_touch = -1
    elif event is InputEventScreenDrag and event.index == look_touch:
        _rotate_view(event.position - last_touch)
        last_touch = event.position

func _rotate_view(delta: Vector2) -> void:
    rotate_y(-delta.x * 0.004)
    pitch = clamp(pitch - delta.y * 0.004, -1.35, 1.35)
    $Head.rotation.x = pitch

func set_touch_axis(axis: String, pressed: bool) -> void:
    match axis:
        "forward": touch_move.y = -1.0 if pressed else 0.0
        "back": touch_move.y = 1.0 if pressed else 0.0
        "left": touch_move.x = -1.0 if pressed else 0.0
        "right": touch_move.x = 1.0 if pressed else 0.0

func request_jump() -> void:
    jump_requested = true

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    if (Input.is_action_just_pressed("ui_accept") or jump_requested) and is_on_floor():
        velocity.y = jump_velocity
    jump_requested = false
    var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if touch_move.length() > 0.01:
        input_dir = touch_move
    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    velocity.x = direction.x * move_speed if direction else move_toward(velocity.x, 0, move_speed)
    velocity.z = direction.z * move_speed if direction else move_toward(velocity.z, 0, move_speed)
    move_and_slide()
