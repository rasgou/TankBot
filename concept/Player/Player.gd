class_name Player extends Node
## Reads VR controller or gamepad input and forwards movement to a TankBot.

## TankBot instance that receives movement commands.
@export var tankbot: TankBot
## Index of the connected gamepad to read.
@export var controller_id: int = 0
## VR controller that supplies movement input.  When missing or not tracked,
## the gamepad left analog stick is used.
@export var xr_controller: XRController3D
## Radial stick deadzone; smaller inputs are treated as zero.
@export_range(0.0, 0.5, 0.01) var deadzone: float = 0.15
## Maximum interval between repeated movement commands, in seconds.
@export_range(0.01, 1.0, 0.01) var send_interval: float = 0.1

var _send_elapsed: float = 0.0
var _last_input: Vector2 = Vector2.ZERO
var _last_command_error: Error = OK

## Reads VR/controller or gamepad movement and sends movement updates to the bot.
func _process(delta: float) -> void:
	if tankbot == null:
		return

	var stick: Vector2 = _get_movement_input()

	if stick.length() < deadzone:
		stick = Vector2.ZERO
	else:
		stick = stick.normalized() * inverse_lerp(deadzone, 1.0, minf(stick.length(), 1.0))

	_send_elapsed += delta
	if _send_elapsed >= send_interval or stick != _last_input:
		_last_command_error = tankbot.move_tankbot(stick)
		_last_input = stick
		_send_elapsed = 0.0

func _get_movement_input() -> Vector2:
	if xr_controller != null and xr_controller.get_is_active():
		var vr_stick: Vector2 = xr_controller.get_vector2(&"primary")
		if vr_stick == Vector2.ZERO:
			vr_stick = xr_controller.get_vector2(&"thumbstick")
		if vr_stick != Vector2.ZERO:
			return Vector2(vr_stick.x, -vr_stick.y)

	if not Input.get_connected_joypads().has(controller_id):
		return Vector2.ZERO
	return Vector2(
		Input.get_joy_axis(controller_id, JOY_AXIS_LEFT_X),
		Input.get_joy_axis(controller_id, JOY_AXIS_LEFT_Y)
	)
