# SPDX-License-Identifier: GPL-3.0-or-later
class_name TwoScreens
extends Node
## The carousel on a dual-screen device: while its lower screen shows, the games, their title and their hints, the
## consoles' rail and the server's consoles are drawn there, its camera standing where the carousel's does; the consoles
## and the boxes stay on the main screen. Otherwise everything is on the main one.

## The parts went to the lower screen, or came back.
signal moved
## A touch on the lower screen, [param seen_on].
signal touched(event: InputEvent, seen_on: Viewport)

## The carousel's camera, where the lower screen's stands.
var camera: Camera3D
var _share: ScreenShare


func _init(parts: Array[Node]) -> void:
	_share = ScreenShare.new(parts)


func _ready() -> void:
	SecondScreen.shown_changed.connect(_follow)
	SecondScreen.touched.connect(_touch)
	if SecondScreen.is_shown():
		_follow(true)


func _exit_tree() -> void:
	# Its parts on the lower screen are the carousel's own, though out of its tree: gone with it, at once.
	_share.free_shared()


func is_shared() -> bool:
	return _share.is_shared()


func _follow(shown: bool) -> void:
	if shown == _share.is_shared():
		return
	if shown:
		_share.share(SecondScreen.stage)
		SecondScreen.viewport.size_changed.connect(_lay_out)
		_lay_out()
	else:
		SecondScreen.viewport.size_changed.disconnect(_lay_out)
		_share.take_back()
	Diagnostics.trace("carousel", "the games %s" % ("on the lower screen" if shown else "here"))
	moved.emit()


func _touch(event: InputEvent) -> void:
	touched.emit(event, SecondScreen.viewport)


func _lay_out() -> void:
	SecondScreen.camera.global_transform = camera.global_transform
	# What the games' places read their size from: aimed, a camera keeps its field of view but draws a frustum.
	SecondScreen.camera.fov = camera.fov
	StageLens.aim(SecondScreen.camera, camera.fov, ScreenLayout.at(SecondScreen.viewport))
