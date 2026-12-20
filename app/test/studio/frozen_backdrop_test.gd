# SPDX-License-Identifier: GPL-3.0-or-later
extends GdUnitTestSuite


var _veil := Backdrop.veil


func before_test() -> void:
	Backdrop.veil = true


func after_test() -> void:
	Backdrop.veil = _veil


func test_a_frozen_backdrop_never_moves_and_hides_no_other() -> void:
	var shown: Cyclorama = auto_free(Cyclorama.new())
	add_child(shown)
	var frozen: Cyclorama = auto_free(Cyclorama.new())
	frozen.frozen = true
	# In front of the one shown, on a higher layer: a backdrop that is not frozen there would stop it.
	var front: CanvasLayer = auto_free(CanvasLayer.new())
	front.layer = 1
	add_child(front)
	front.add_child(frozen)
	await await_idle_frame()
	var frozen_at := _veil_time(frozen)
	var shown_at := _veil_time(shown)
	for frame in 5:
		await await_idle_frame()
	assert_float(_veil_time(frozen)).is_equal(frozen_at)
	assert_float(_veil_time(shown)).is_greater(shown_at)


## The time of the veil [param backdrop] draws over its wall, as its shader is given it; 0 before it is first given.
func _veil_time(backdrop: Cyclorama) -> float:
	for rect: ColorRect in backdrop.find_children("*", "ColorRect", true, false):
		var drawn := rect.material as ShaderMaterial
		if drawn and drawn.shader.resource_path.ends_with("pixel_veil.gdshader"):
			var given: Variant = drawn.get_shader_parameter(&"t")
			if given == null:
				return 0.0
			var time: float = given
			return time
	return NAN
