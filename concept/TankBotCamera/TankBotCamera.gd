class_name TankBotCamera
extends Node
## Receives the Freenove TankBot JPEG video stream and displays it on a 3D mesh.

signal connected_to_camera_server
signal disconnected_from_camera_server
signal frame_received(image: Image)
signal connection_failed(error: Error)

const DEFAULT_IP: String = "10.42.0.1"
const DEFAULT_PORT: int = 8003
const MAX_FRAME_BYTES: int = 16 * 1024 * 1024

@export var ip: String = DEFAULT_IP
@export_range(1, 65535) var port: int = DEFAULT_PORT
@export var target: MeshInstance3D
@export_range(0.1, 10.0, 0.1) var reconnect_interval: float = 1.0
## Reconnect if no complete JPEG frame arrives for this many seconds.
@export_range(1.0, 60.0, 0.5) var frame_timeout: float = 5.0

var _socket: StreamPeerTCP = StreamPeerTCP.new()
var _receive_buffer: PackedByteArray = PackedByteArray()
var _was_connected: bool = false
var _reconnect_elapsed: float = 0.0
var _frame_elapsed: float = 0.0
var _texture: ImageTexture
var _material: StandardMaterial3D

func _ready() -> void:
	# Prepare the placeholder material before opening the TCP stream.
	_configure_material()
	As.ok(connect_to_camera())

func _configure_material() -> void:
	# The quad uses a dark placeholder until the first JPEG frame arrives.
	if target == null:
		return
	var placeholder: Image = Image.create(400, 300, false, Image.FORMAT_RGB8)
	placeholder.fill(Color(0.08, 0.08, 0.08))
	_texture = ImageTexture.create_from_image(placeholder)
	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.albedo_texture = _texture
	_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	target.material_override = _material

func _process(delta: float) -> void:
	# Polling advances the TCP connection state without blocking the game loop.
	var poll_error: Error = _socket.poll()
	if poll_error != OK:
		connection_failed.emit(poll_error)
		disconnect_from_camera()
		return
	var status: int = _socket.get_status()
	# Read complete framed JPEG payloads whenever the stream is connected.
	if status == StreamPeerTCP.STATUS_CONNECTED:
		_reconnect_elapsed = 0.0
		if not _was_connected:
			_was_connected = true
			_frame_elapsed = 0.0
			_receive_buffer.clear()
			connected_to_camera_server.emit()
		_read_frames()
		_frame_elapsed += delta
		if _frame_elapsed >= frame_timeout:
			_frame_elapsed = 0.0
			connection_failed.emit(ERR_CONNECTION_ERROR)
			disconnect_from_camera()
	# Retry periodically while the server is offline or disconnected.
	elif status == StreamPeerTCP.STATUS_NONE:
		if _was_connected:
			_was_connected = false
			disconnected_from_camera_server.emit()
		_reconnect_elapsed += delta
		if _reconnect_elapsed >= reconnect_interval:
			_reconnect_elapsed = 0.0
			var error: Error = connect_to_camera(ip, port)
			if error != OK:
				connection_failed.emit(error)
	# Report socket errors and notify listeners that streaming stopped.
	elif status == StreamPeerTCP.STATUS_ERROR:
		if _was_connected:
			_was_connected = false
			disconnected_from_camera_server.emit()
		connection_failed.emit(ERR_CONNECTION_ERROR)

## Opens the TankBot TCP video stream on [param ip]:[param port].
func connect_to_camera(host_ip: String = ip, host_port: int = port) -> Error:
	# Reset an existing connection before starting the requested one.
	ip = host_ip
	port = host_port
	if _socket.get_status() == StreamPeerTCP.STATUS_CONNECTED:
		_socket.disconnect_from_host()
		_was_connected = false
	_receive_buffer.clear()
	_reconnect_elapsed = 0.0
	# A successful status is polled by _process; it is not immediate here.
	var error: Error = _socket.connect_to_host(ip, port)
	if error != OK:
		connection_failed.emit(error)
	return error

## Closes the camera stream.
func disconnect_from_camera() -> void:
	# Closing here also invalidates the partial frame currently in the buffer.
	_socket.disconnect_from_host()
	_receive_buffer.clear()
	if _was_connected:
		_was_connected = false
		disconnected_from_camera_server.emit()

## Returns whether the TCP camera stream is connected.
func is_connected_to_camera() -> bool:
	# Return the socket's current live connection status.
	return _socket.get_status() == StreamPeerTCP.STATUS_CONNECTED

func _read_frames() -> void:
	# Avoid work until the TCP socket has delivered at least one byte.
	var available: int = _socket.get_available_bytes()
	if available <= 0:
		return
	var result: Array = _socket.get_data(available)
	if As.int(result[0]) != OK:
		return
	_receive_buffer.append_array(As.PackedByteArray(result[1]))
	# The server sends each frame as a little-endian 32-bit size and JPEG bytes.
	while _receive_buffer.size() >= 4:
		var frame_size: int = _receive_buffer.decode_u32(0)
		if frame_size <= 0:
			_receive_buffer = _receive_buffer.slice(1)
			continue
		if frame_size > MAX_FRAME_BYTES:
			connection_failed.emit(ERR_OUT_OF_MEMORY)
			disconnect_from_camera()
			return
		# Keep waiting when only part of a frame has arrived.
		if _receive_buffer.size() < frame_size + 4:
			return
		var jpeg: PackedByteArray = _receive_buffer.slice(4, frame_size + 4)
		_receive_buffer = _receive_buffer.slice(frame_size + 4)
		var image: Image = Image.new()
		var error: Error = image.load_jpg_from_buffer(jpeg)
		if error != OK:
			continue
		# Preserve the texture object when dimensions match for efficient updates.
		if _texture == null:
			_texture = ImageTexture.create_from_image(image)
		elif _texture.get_image() != null and _texture.get_image().get_size() == image.get_size():
			_texture.update(image)
		else:
			_texture = ImageTexture.create_from_image(image)
		if _material != null:
			_material.albedo_texture = _texture
		_frame_elapsed = 0.0
		frame_received.emit(image)
