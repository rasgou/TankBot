class_name TankBot extends Node
## This class contains the interface to connect to the TankBot and send commands to it.

## Emitted when a TCP connection to the bot becomes available.
signal connected_to_tankbot
## Emitted when an established TCP connection is lost or closed.
signal disconnected_from_tankbot
## Emitted when establishing or polling the TCP connection fails.
## [param error] contains the connection error code.
signal connection_failed(error: Error)
## Emitted for each complete newline-delimited message received from the bot.
## [param message] contains one complete UTF-8 protocol message.
signal message_received(message: String)

## Default IP used for TankBot commands.
const DEFAULT_IP: String = '10.42.0.1'
## Default TCP port used for TankBot commands.
const DEFAULT_PORT: int = 5003
## Maximum absolute motor speed supported by the bot.
const MOTOR_MAX: int = 4095

@export_range(0, 1, 0.01) var sensitivity: float = 0.95
@export_range(0, 1, 0.01) var max_movement: float = 0.375

## Supported LED behavior modes.
enum LedMode {
	## Turn the LEDs off.
	OFF,
	## Set a fixed RGB color.
	MANUAL,
	## Animate a chasing light.
	CHASING,
	## Blink using the selected RGB color.
	BLINK,
	## Breathe using the selected RGB color.
	BREATHING,
	## Animate a rainbow breathing effect.
	RAINBOW_BREATHING,
}
## Selectable servo motors on the robot.
enum Servo {
	## Gripper servo.
	GRIPPER,
	## Lift servo.
	LIFT,
}
## Supported built-in robot actions.
enum Action {
	## Move forward and grip an object.
	GRIP,
	## Release the gripped object.
	RELEASE,
}
## Supported robot movement modes.
enum Mode {
	## Accept direct movement commands.
	FREE_CONTROL,
	## Use the robot's obstacle avoidance behavior.
	OBSTACLE_AVOIDANCE,
	## Use line following and obstacle clearing behavior.
	LINE_FOLLOWING,
}

var _socket: StreamPeerTCP = StreamPeerTCP.new()
var _receive_buffer: PackedByteArray = PackedByteArray()
var _was_connected: bool = false

func _ready() -> void:
	As.ok(connection_failed.connect(_log_connection_error))
	As.ok(connect_to_tankbot())
	prints('Connected:', is_connected_to_tankbot())

func _log_connection_error(error: Error) -> void:
	prints('Connection error:', error_string(error))

## Polls socket state and dispatches complete messages received from the bot.
func _process(_delta: float) -> void:
	var poll_error: Error = _socket.poll()
	if poll_error != OK:
		connection_failed.emit(poll_error)
		return
	var status: int = _socket.get_status()
	if status == StreamPeerTCP.STATUS_CONNECTED:
		if not _was_connected:
			_was_connected = true
			connected_to_tankbot.emit()
			_receive_buffer.clear()
		_read_messages()
	elif _was_connected:
		_was_connected = false
		disconnected_from_tankbot.emit()
	elif status == StreamPeerTCP.STATUS_ERROR:
		connection_failed.emit(ERR_CONNECTION_ERROR)

## Starts a TCP connection to the bot at [param ip] and [param port].
## Returns [constant OK] when the connection attempt starts successfully.
func connect_to_tankbot(ip: String = DEFAULT_IP, port: int = DEFAULT_PORT) -> Error:
	disconnect_from_tankbot()
	var error: Error = _socket.connect_to_host(ip, port)
	if error != OK:
		connection_failed.emit(error)
	return error

## Closes the connection and clears any partially received message.
func disconnect_from_tankbot() -> void:
	_socket.disconnect_from_host()
	_receive_buffer.clear()
	if _was_connected:
		_was_connected = false
		disconnected_from_tankbot.emit()

## Returns whether the command socket is currently connected.
func is_connected_to_tankbot() -> bool:
	return _socket.get_status() == StreamPeerTCP.STATUS_CONNECTED

## Drives the tank using [param input], where x steers and negative y moves forward.
## Each input component is clamped to -1..1 and mixed into normalized track speeds.
## Returns [constant OK] when the command is written to the socket.
func move_tankbot(input: Vector2) -> Error:
	var throttle: float = clampf(_apply_sensitivity(-input.y), -1.0, 1.0)
	var steering: float = clampf(_apply_sensitivity(input.x), -1.0, 1.0)
	var left_track: float = throttle + steering
	var right_track: float = throttle - steering
	var scale: float = maxf(1.0, maxf(absf(left_track), absf(right_track)))
	left_track = left_track / scale
	right_track = right_track / scale
	var left_speed: int = roundi(left_track * MOTOR_MAX)
	var right_speed: int = roundi(right_track * MOTOR_MAX)
	return send_command("CMD_MOTOR", [left_speed, right_speed])

## Sends a zero-speed command to both tracks.
func stop_tankbot() -> Error:
	return send_command("CMD_MOTOR", [0, 0])

## Sets an LED [param mode], [param color], and four-LED [param data] mask.
## [param data] uses the protocol range 0..15; color channels are converted to 0..255.
func set_led(mode: LedMode, color: Color = Color.BLACK, data: int = 15) -> Error:
	var red: int = roundi(clampf(color.r, 0.0, 1.0) * 255.0)
	var green: int = roundi(clampf(color.g, 0.0, 1.0) * 255.0)
	var blue: int = roundi(clampf(color.b, 0.0, 1.0) * 255.0)
	return send_command("CMD_LED", [mode, red, green, blue, clampi(data, 0, 15)])

## Sets [param servo] to [param angle], clamped to the supported 90..150 degree range.
func set_servo(servo: Servo, angle: int) -> Error:
	return send_command("CMD_SERVO", [servo, clampi(angle, 90, 150)])

## Performs the selected [param action].
func perform_action(action: Action) -> Error:
	return send_command("CMD_ACTION", [action])

## Selects the bot's [param mode] of operation.
func set_mode(mode: Mode) -> Error:
	return send_command("CMD_MODE", [mode])

## Enables ultrasonic ranging with the protocol [param data] value.
func enable_sonic(data: int = 1) -> Error:
	return send_command("CMD_SONIC", [data])

## Sends a command name and ordered [param parameters] using the protocol's newline framing.
## Returns [constant ERR_UNAVAILABLE] if the bot is not connected.
func send_command(command: String, parameters: Array[Variant] = []) -> Error:
	if not is_connected_to_tankbot(): return ERR_UNAVAILABLE
	var fields: PackedStringArray = PackedStringArray([command])
	for parameter: Variant in parameters:
		fields = fields + PackedStringArray([str(parameter)])
	var payload: String = "#".join(fields) + "\n"
	return _socket.put_data(payload.to_utf8_buffer())

func _read_messages() -> void:
	var available: int = _socket.get_available_bytes()
	if available <= 0: return
	var result: Array = _socket.get_data(available)
	if As.int(result[0]) != OK: return
	var received_bytes: PackedByteArray = As.PackedByteArray(result[1])
	_receive_buffer.append_array(received_bytes)
	var newline_index: int = _receive_buffer.find(10)
	while newline_index >= 0:
		var msg: String = _receive_buffer.slice(0, newline_index).get_string_from_utf8().strip_edges()
		if not msg.is_empty():
			message_received.emit(msg)
		_receive_buffer = _receive_buffer.slice(newline_index + 1)
		newline_index = _receive_buffer.find(10)

func _apply_sensitivity(value: float) -> float:
	var magnitude: float = absf(clampf(value * max_movement, -1.0, 1.0))
	var ease_strength: float = clampf(1.0 - sensitivity, 0.0, 1.0)
	var eased_magnitude: float = 3.0 * magnitude * magnitude - 2.0 * magnitude * magnitude * magnitude
	var curved_magnitude: float = lerpf(magnitude, eased_magnitude, ease_strength)
	return -curved_magnitude if value < 0.0 else curved_magnitude
