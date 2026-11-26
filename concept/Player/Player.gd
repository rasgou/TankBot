class_name Player extends Node
## Reads a gamepad's left analog stick and forwards movement to a TankBot.

## TankBot instance that receives movement commands.
@export var tankbot: TankBot
## Index of the connected gamepad to read.
@export var controller_id: int = 0
## Radial stick deadzone; smaller inputs are treated as zero.
@export_range(0.0, 0.5, 0.01) var deadzone: float = 0.15
## Maximum interval between repeated movement commands, in seconds.
@export_range(0.01, 1.0, 0.01) var send_interval: float = 0.1

var _send_elapsed: float = 0.0
var _last_input: Vector2 = Vector2.ZERO

var _last_command_error: Error = OK

## Reads the selected gamepad's left stick and sends movement updates to the bot.
func _process(delta: float) -> void:
	if tankbot == null:
		return

	if not Input.get_connected_joypads().has(controller_id):
		if _last_input != Vector2.ZERO:
			_last_command_error = tankbot.stop_tankbot()
			_last_input = Vector2.ZERO
		return

	var stick: Vector2 = Vector2(
		Input.get_joy_axis(controller_id, JOY_AXIS_LEFT_X),
		Input.get_joy_axis(controller_id, JOY_AXIS_LEFT_Y)
	)
	if stick.length() < deadzone:
		stick = Vector2.ZERO
	else:
		stick = stick.normalized() * inverse_lerp(deadzone, 1.0, minf(stick.length(), 1.0))

	_send_elapsed += delta
	if _send_elapsed >= send_interval or stick != _last_input:
		_last_command_error = tankbot.move_tankbot(stick)
		_last_input = stick
		_send_elapsed = 0.0
