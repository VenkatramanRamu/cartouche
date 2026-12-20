# SPDX-License-Identifier: GPL-3.0-or-later
extends GdUnitTestSuite
## The lower screen's parts that need no device: the frames it sends, the desktop window's touches.


func test_a_frame_is_sent_when_drawn_not_at_once_after_the_last_and_the_last_before_rest_whenever_none_is_on_its_way() -> void:
	assert_bool(FrameSender.due(true, false, false, 1000000)).is_true()
	assert_bool(FrameSender.due(true, false, false, 0)).is_false()
	assert_bool(FrameSender.due(false, false, false, 1000000)).is_false()
	assert_bool(FrameSender.due(false, true, false, 0)).is_true()
	assert_bool(FrameSender.due(true, true, true, 1000000)).is_false()


func test_the_desktop_window_tells_fingers_as_touches_of_the_canvas_and_a_click_only_once() -> void:
	# A window twice as wide as tall shows a view of 200 × 100 px at half size, its canvas of 400 × 200 px.
	var shown := Vector2(300.0, 50.0)
	var view := Vector2(200.0, 100.0)
	var canvas := Vector2(400.0, 200.0)
	var finger := InputEventScreenTouch.new()
	finger.pressed = true
	finger.position = Vector2(150.0, 25.0)
	var pressed := DesktopWindow.touch_of(finger, shown, view, canvas) as InputEventScreenTouch
	assert_bool(pressed.pressed).is_true()
	assert_vector(pressed.position).is_equal_approx(Vector2(200.0, 100.0), Vector2(0.01, 0.01))
	var moved := InputEventScreenDrag.new()
	moved.position = Vector2(100.0, 0.0)
	var dragged := DesktopWindow.touch_of(moved, shown, view, canvas) as InputEventScreenDrag
	assert_vector(dragged.position).is_equal_approx(Vector2(0.0, 0.0), Vector2(0.01, 0.01))
	# A click comes as a finger too, the mouse emulating touches: the click itself presses nothing.
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	assert_object(DesktopWindow.touch_of(click, shown, view, canvas)).is_null()
