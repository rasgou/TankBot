class_name LookAroundCamera
extends Node
## Controls an abstract neck/camera pivot using VR head tracking or the
## gamepad right analog stick. The camera quad remains fixed in place.

@export var xr_origin: XROrigin3D
@export var xr_camera: XRCamera3D
@export var neck_pivot: Node3D
@export var controller_id: int = 0
@export var vr_interface_name: StringName = &"OpenXR"
## Set to true only when VR is installed and expected to be used.
@export var enable_vr: bool = false
@export_range(0.0, 0.5, 0.01) var stick_deadzone: float = 0.12
@export_range(0.0, 1.0, 0.01) var stick_smoothness: float = 0.12
@export_range(0.0, 1.0, 0.01) var head_smoothness: float = 0.08
@export_range(0.0, 75.0, 1.0) var max_yaw_degrees: float = 60.0
@export_range(0.0, 75.0, 1.0) var max_pitch_degrees: float = 45.0

var vr_active: bool = false
var _xr_interface: XRInterface
var _base_neck_transform: Transform3D
var _stick_look: Vector2 = Vector2.ZERO
var _head_reference_basis: Basis = Basis.IDENTITY
var _head_reference_ready: bool = false

func _ready() -> void:
	if neck_pivot != null:
		_base_neck_transform = neck_pivot.transform
		_try_initialize_vr()

func _try_initialize_vr() -> void:
	if not enable_vr:
		vr_active = false
		return
	var interface: XRInterface = XRServer.find_interface(vr_interface_name)
	if interface == null:
		vr_active = false
		return
	if interface.initialize():
		_xr_interface = interface
		vr_active = true
		get_viewport().use_xr = true
		if xr_origin != null:
			xr_origin.visible = true
	else:
		vr_active = false

func _process(delta: float) -> void:
	if neck_pivot == null:
		return

	var yaw: float
	var pitch: float
	if enable_vr and vr_active and xr_camera != null:
		var offset: Vector2 = _get_vr_head_look()
		yaw = clampf(offset.x, -1.0, 1.0) * deg_to_rad(max_yaw_degrees)
		pitch = clampf(offset.y, -1.0, 1.0) * deg_to_rad(max_pitch_degrees)
	else:
		var stick: Vector2 = _get_right_stick()
		if stick.length() < stick_deadzone:
			stick = Vector2.ZERO
		else:
			stick = stick.normalized() * inverse_lerp(stick_deadzone, 1.0, minf(stick.length(), 1.0))
		var smoothing: float = 1.0 - exp(-delta / maxf(stick_smoothness, 0.001))
		_stick_look = _stick_look.lerp(stick, smoothing)
		yaw = -_stick_look.x * deg_to_rad(max_yaw_degrees)
		pitch = -_stick_look.y * deg_to_rad(max_pitch_degrees)

	var target_transform: Transform3D = _base_neck_transform
	target_transform.basis = _base_neck_transform.basis * Basis.from_euler(Vector3(pitch, yaw, 0.0))
	neck_pivot.transform = target_transform

func _get_right_stick() -> Vector2:
	if not Input.get_connected_joypads().has(controller_id):
		return Vector2.ZERO
	return Vector2(
		Input.get_joy_axis(controller_id, JOY_AXIS_RIGHT_X),
		-Input.get_joy_axis(controller_id, JOY_AXIS_RIGHT_Y)
	)

## Returns the head look as normalized x/y offsets.  The reference pose is
## established once and is not a head-position calibration value.
func _get_vr_head_look() -> Vector2:
	var basis: Basis = xr_camera.global_transform.basis
	if not _head_reference_ready:
		_head_reference_basis = basis
		_head_reference_ready = true

	var relative: Basis = _head_reference_basis.inverse() * basis
	var forward: Vector3 = relative * Vector3.FORWARD
	var up: Vector3 = relative * Vector3.UP
	var horizontal: float = clampf(forward.x / maxf(absf(forward.z), 0.001), -1.0, 1.0)
	var vertical: float = clampf(up.y, -1.0, 1.0)
	if forward.z < 0.0:
		vertical = clampf(forward.y, -1.0, 1.0)
	else:
		vertical = clampf(-forward.y, -1.0, 1.0)

	var result: Vector2 = Vector2(horizontal, vertical)
	var smoothing: float = 1.0 - exp(-get_process_delta_time() / maxf(head_smoothness, 0.001))
	return _stick_look.lerp(result, smoothing)
