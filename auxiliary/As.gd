class_name As
## Used to have type-safety when casting or dealing with variants.

## Type name of the variant.
static func type_name(value: Variant) -> String:
	var t: int = typeof(value)
	if t != TYPE_OBJECT:
		return type_string(t)
	if value == null:
		return 'Nil.Object'
	var o: Object = As.Object(value)
	var s: Variant = o.get_script()
	if s == null:
		return o.get_class()
	return o.get_class() + '."' + (As.Object(s) as Script).resource_path.get_file() + '"'

## Type and code of the exact variant value.
static func repr(value: Variant) -> String:
	if value == null:
		return '`---`' if typeof(value) == TYPE_OBJECT else '---'
	if value is float:
		return str(As.float_code.call(value))
	if value is NodePath:
		return '^' + str(value)
	if value is Node:
		return '$' + str((As.Object(value) as Node).get_path())
	if value is Object:
		return As.type_name(value) + '.`' + str(value) + '`'
	return var_to_str(value)

## Content code for the exact variant value.
static func code(value: Variant) -> String:
	if value == null:
		return 'instance_from_id(0)' if typeof(value) == TYPE_OBJECT else 'null'
	if value is float:
		return str(As.float_code.call(value))
	if value is PackedColorArray or value is PackedVector2Array or value is PackedVector3Array:
		var t: String = As.type_name(value)
		return t + '(' + str(value).replace('(', t.substr(6, t.length()-11) + '(') + ')'
	if value is NodePath:
		return '^' + str(value)
	if value is Node:
		var node: Node = As.Object(value) as Node
		if node.is_inside_tree():
			return '($' + str(node.get_path()) + ' as ' + As.type_name(value) + ')'
	if value is Object:
		return '(instance_from_id(' + str(As.instance_id.call(value)) + ') as ' + As.type_name(value) + ')'
	return var_to_str(value)

## Integer division operator without the warning.
static func div(numerator: int, denominator: int) -> int:
	@warning_ignore('integer_division') return numerator / denominator

## Integer division operator without the warning.
static func div2i(numerator: Vector2i, denominator: int) -> Vector2i:
	@warning_ignore('integer_division') return numerator / denominator

## Integer division operator without the warning.
static func div2v(numerator: Vector2i, denominator: Vector2i) -> Vector2i:
	@warning_ignore('integer_division') return numerator / denominator

## If the value is an error, log it (and pause the execution if in the editor).
static func ok(error: Error) -> void:
	if error == OK: return
	push_error(error_string(error))
	assert(false)

## If the value is true, log an out of memory error (and pause the execution if in the editor).
static func ok_memory(err_out_of_memory: bool) -> void:
	if not err_out_of_memory: return
	push_error(error_string(ERR_OUT_OF_MEMORY))
	assert(false)

## Ignore the parameter's return value.
static func none(_ignore: Variant) -> void:
	return

# === CASTS ===

## Ignore the parameter's return value, returning null instead.
static func Nil(_ignore: Variant) -> Variant:
	return null

## Cast a variant to a boolean, asserting type-safety.
static func bool(value: Variant) -> bool:
	return true if value else false

## Cast a variant to an integer, asserting type-safety.
static func int(value: Variant) -> int:
	return PackedInt64Array([type_convert(value, TYPE_INT)])[0]

## Cast a variant to a float, asserting type-safety.
static func float(value: Variant) -> float:
	return PackedFloat64Array([type_convert(value, TYPE_FLOAT)])[0]

## Cast a variant to a string, asserting type-safety.
static func String(value: Variant) -> String:
	return str(value)

## Cast a variant to a Vector2, asserting type-safety.
static func Vector2(value: Variant) -> Vector2:
	return PackedVector2Array([type_convert(value, TYPE_VECTOR2)])[0]

## Cast a variant to a Vector2i, asserting type-safety.
static func Vector2i(value: Variant) -> Vector2i:
	return Array([type_convert(value, TYPE_VECTOR2I)], TYPE_VECTOR2I, &'', null) as Array[Vector2i][0]

## Cast a variant to a Rect2, asserting type-safety.
static func Rect2(value: Variant) -> Rect2:
	return Array([type_convert(value, TYPE_RECT2)], TYPE_RECT2, &'', null) as Array[Rect2][0]

## Cast a variant to a Rect2i, asserting type-safety.
static func Rect2i(value: Variant) -> Rect2i:
	return Array([type_convert(value, TYPE_RECT2I)], TYPE_RECT2I, &'', null) as Array[Rect2i][0]

## Cast a variant to a Vector3, asserting type-safety.
static func Vector3(value: Variant) -> Vector3:
	return PackedVector3Array([type_convert(value, TYPE_VECTOR3)])[0]

## Cast a variant to a Vector3i, asserting type-safety.
static func Vector3i(value: Variant) -> Vector3i:
	return Array([type_convert(value, TYPE_VECTOR3I)], TYPE_VECTOR3I, &'', null) as Array[Vector3i][0]

## Cast a variant to a Transform2D, asserting type-safety.
static func Transform2D(value: Variant) -> Transform2D:
	return Array([type_convert(value, TYPE_TRANSFORM2D)], TYPE_TRANSFORM2D, &'', null) as Array[Transform2D][0]

## Cast a variant to a Vector4, asserting type-safety.
static func Vector4(value: Variant) -> Vector4:
	return Array([type_convert(value, TYPE_VECTOR4)], TYPE_VECTOR4, &'', null) as Array[Vector4][0]

## Cast a variant to a Vector4i, asserting type-safety.
static func Vector4i(value: Variant) -> Vector4i:
	return Array([type_convert(value, TYPE_VECTOR4I)], TYPE_VECTOR4I, &'', null) as Array[Vector4i][0]

## Cast a variant to a Plane, asserting type-safety.
static func Plane(value: Variant) -> Plane:
	return Array([type_convert(value, TYPE_PLANE)], TYPE_PLANE, &'', null) as Array[Plane][0]

## Cast a variant to a Quaternion, asserting type-safety.
static func Quaternion(value: Variant) -> Quaternion:
	return Array([type_convert(value, TYPE_QUATERNION)], TYPE_QUATERNION, &'', null) as Array[Quaternion][0]

## Cast a variant to an AABB, asserting type-safety.
static func AABB(value: Variant) -> AABB:
	return Array([type_convert(value, TYPE_AABB)], TYPE_AABB, &'', null) as Array[AABB][0]

## Cast a variant to a Basis, asserting type-safety.
static func Basis(value: Variant) -> Basis:
	return Array([type_convert(value, TYPE_BASIS)], TYPE_BASIS, &'', null) as Array[Basis][0]

## Cast a variant to a Transform3D, asserting type-safety.
static func Transform3D(value: Variant) -> Transform3D:
	return Array([type_convert(value, TYPE_TRANSFORM3D)], TYPE_TRANSFORM3D, &'', null) as Array[Transform3D][0]

## Cast a variant to a Projection, asserting type-safety.
static func Projection(value: Variant) -> Projection:
	return Array([type_convert(value, TYPE_PROJECTION)], TYPE_PROJECTION, &'', null) as Array[Projection][0]

## Cast a variant to a Color, asserting type-safety.
static func Color(value: Variant) -> Color:
	return PackedColorArray([type_convert(value, TYPE_COLOR)])[0]

## Cast a variant to a StringName, asserting type-safety.
static func StringName(value: Variant) -> StringName:
	return str(value)

## Cast a variant to a NodePath, asserting type-safety.
static func NodePath(value: Variant) -> NodePath:
	return str(value)

## Cast a variant to a RID, asserting type-safety.
static func RID(value: Variant) -> RID:
	return Array([type_convert(value, TYPE_RID)], TYPE_RID, &'', null) as Array[RID][0]

## Cast a variant to an object, asserting type-safety.
static func Object(value: Variant) -> Object:
	return instance_from_id(As.int(As.instance_id.call(value)) if value is Object else 0)

## Cast a variant to a Callable, asserting type-safety.
static func Callable(value: Variant) -> Callable:
	return Array([type_convert(value, TYPE_CALLABLE)], TYPE_CALLABLE, &'', null) as Array[Callable][0]

## Cast a variant to a Signal, asserting type-safety.
static func Signal(value: Variant) -> Signal:
	return Array([type_convert(value, TYPE_SIGNAL)], TYPE_SIGNAL, &'', null) as Array[Signal][0]

## Cast a variant to a Dictionary, asserting type-safety.
static func Dictionary(value: Variant) -> Dictionary:
	return Array([type_convert(value, TYPE_DICTIONARY)], TYPE_DICTIONARY, &'', null) as Array[Dictionary][0]

## Cast a variant to an Array, asserting type-safety.
static func Array(value: Variant) -> Array:
	return Array([type_convert(value, TYPE_ARRAY)], TYPE_ARRAY, &'', null) as Array[Array][0]

## Cast a variant to a PackedByteArray, asserting type-safety.
static func PackedByteArray(value: Variant) -> PackedByteArray:
	return Array([type_convert(value, TYPE_PACKED_BYTE_ARRAY)], TYPE_PACKED_BYTE_ARRAY, &'', null) as Array[PackedByteArray][0]

## Cast a variant to a PackedInt32Array, asserting type-safety.
static func PackedInt32Array(value: Variant) -> PackedInt32Array:
	return Array([type_convert(value, TYPE_PACKED_INT32_ARRAY)], TYPE_PACKED_INT32_ARRAY, &'', null) as Array[PackedInt32Array][0]

## Cast a variant to a PackedInt64Array, asserting type-safety.
static func PackedInt64Array(value: Variant) -> PackedInt64Array:
	return Array([type_convert(value, TYPE_PACKED_INT64_ARRAY)], TYPE_PACKED_INT64_ARRAY, &'', null) as Array[PackedInt64Array][0]

## Cast a variant to a PackedFloat32Array, asserting type-safety.
static func PackedFloat32Array(value: Variant) -> PackedFloat32Array:
	return Array([type_convert(value, TYPE_PACKED_FLOAT32_ARRAY)], TYPE_PACKED_FLOAT32_ARRAY, &'', null) as Array[PackedFloat32Array][0]

## Cast a variant to a PackedFloat64Array, asserting type-safety.
static func PackedFloat64Array(value: Variant) -> PackedFloat64Array:
	return Array([type_convert(value, TYPE_PACKED_FLOAT64_ARRAY)], TYPE_PACKED_FLOAT64_ARRAY, &'', null) as Array[PackedFloat64Array][0]

## Cast a variant to a PackedStringArray, asserting type-safety.
static func PackedStringArray(value: Variant) -> PackedStringArray:
	return Array([type_convert(value, TYPE_PACKED_STRING_ARRAY)], TYPE_PACKED_STRING_ARRAY, &'', null) as Array[PackedStringArray][0]

## Cast a variant to a PackedVector2Array, asserting type-safety.
static func PackedVector2Array(value: Variant) -> PackedVector2Array:
	return Array([type_convert(value, TYPE_PACKED_VECTOR2_ARRAY)], TYPE_PACKED_VECTOR2_ARRAY, &'', null) as Array[PackedVector2Array][0]

## Cast a variant to a PackedVector3Array, asserting type-safety.
static func PackedVector3Array(value: Variant) -> PackedVector3Array:
	return Array([type_convert(value, TYPE_PACKED_VECTOR3_ARRAY)], TYPE_PACKED_VECTOR3_ARRAY, &'', null) as Array[PackedVector3Array][0]

## Cast a variant to a PackedVector4Array, asserting type-safety.
static func PackedVector4Array(value: Variant) -> PackedVector4Array:
	return Array([type_convert(value, TYPE_PACKED_VECTOR4_ARRAY)], TYPE_PACKED_VECTOR4_ARRAY, &'', null) as Array[PackedVector4Array][0]

## Cast a variant to a PackedColorArray, asserting type-safety.
static func PackedColorArray(value: Variant) -> PackedColorArray:
	return Array([type_convert(value, TYPE_PACKED_COLOR_ARRAY)], TYPE_PACKED_COLOR_ARRAY, &'', null) as Array[PackedColorArray][0]

# === GENERIC CASTS ===

## Cast a variant to a typed Array of a basic type, asserting type-safety.
static func Array_B(t: Variant.Type, value: Variant) -> Array:
	return Array(As.Array(value), t, &'Object' if t == TYPE_OBJECT else &'', null)

## Cast a variant to a typed Array of named engine type objects, asserting type-safety.
static func Array_E(t: StringName, value: Variant) -> Array:
	return Array(As.Array(value), TYPE_OBJECT, t, null)

## Cast a variant to a typed Array of script type objects, asserting type-safety.
static func Array_S(t: Script, value: Variant) -> Array:
	return Array(As.Array(value), TYPE_OBJECT, t.get_instance_base_type(), t)

## Cast a variant to a typed Dictionary, asserting type-safety.
static func Dictionary_BB(k: Variant.Type, v: Variant.Type, value: Variant) -> Dictionary:
	return Dictionary(As.Dictionary(value),
		k, &'Object' if k == TYPE_OBJECT else &'', null,
		v, &'Object' if v == TYPE_OBJECT else &'', null,
	)

## Cast a variant to a typed Dictionary, asserting type-safety.
static func Dictionary_BE(k: Variant.Type, v: StringName, value: Variant) -> Dictionary:
	return Dictionary(As.Dictionary(value),
		k, &'Object' if k == TYPE_OBJECT else &'', null,
		TYPE_OBJECT, v, null,
	)

## Cast a variant to a typed Dictionary, asserting type-safety.
static func Dictionary_BS(k: Variant.Type, v: Script, value: Variant) -> Dictionary:
	return Dictionary(As.Dictionary(value),
		k, &'Object' if k == TYPE_OBJECT else &'', null,
		TYPE_OBJECT, v.get_instance_base_type(), v,
	)

## Cast a variant to a typed Dictionary, asserting type-safety.
static func Dictionary_EB(k: StringName, v: Variant.Type, value: Variant) -> Dictionary:
	return Dictionary(As.Dictionary(value),
		TYPE_OBJECT, k, null,
		v, &'Object' if v == TYPE_OBJECT else &'', null,
	)

## Cast a variant to a typed Dictionary, asserting type-safety.
static func Dictionary_EE(k: StringName, v: StringName, value: Variant) -> Dictionary:
	return Dictionary(As.Dictionary(value),
		TYPE_OBJECT, k, null,
		TYPE_OBJECT, v, null,
	)

## Cast a variant to a typed Dictionary, asserting type-safety.
static func Dictionary_ES(k: StringName, v: Script, value: Variant) -> Dictionary:
	return Dictionary(As.Dictionary(value),
		TYPE_OBJECT, k, null,
		TYPE_OBJECT, v.get_instance_base_type(), v,
	)

## Cast a variant to a typed Dictionary, asserting type-safety.
static func Dictionary_SB(k: Script, v: Variant.Type, value: Variant) -> Dictionary:
	return Dictionary(As.Dictionary(value),
		TYPE_OBJECT, k.get_instance_base_type(), k,
		v, &'Object' if v == TYPE_OBJECT else &'', null,
	)

## Cast a variant to a typed Dictionary, asserting type-safety.
static func Dictionary_SE(k: Script, v: StringName, value: Variant) -> Dictionary:
	return Dictionary(As.Dictionary(value),
		TYPE_OBJECT, k.get_instance_base_type(), k,
		TYPE_OBJECT, v, null,
	)

## Cast a variant to a typed Dictionary, asserting type-safety.
static func Dictionary_SS(k: Script, v: Script, value: Variant) -> Dictionary:
	return Dictionary(As.Dictionary(value),
		TYPE_OBJECT, k.get_instance_base_type(), k,
		TYPE_OBJECT, v.get_instance_base_type(), v,
	)

# === PRIMITIVE FUNCTIONS ===

## Returns the object's unique instance ID.
static func instance_id(value: Object) -> int:
	return value.get_instance_id() if value else 0

## Returns the exact code for a float value.
static func float_code(value: float) -> String:
	if is_finite(value):
		return var_to_str(value)
	return str(value).to_upper()

static func script(name: StringName) -> Script:
	if name.contains('.'):
		return load(str(name)) as Script
	for c: Dictionary in ProjectSettings.get_global_class_list():
		if name == As.StringName(c['class']):
			return load(str(c['path'])) as Script
	return null
