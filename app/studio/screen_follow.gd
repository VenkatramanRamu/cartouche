# SPDX-License-Identifier: GPL-3.0-or-later
class_name ScreenFollow
extends RefCounted
## Keeps a part fitted to the screen it is drawn on, which can change: on a dual-screen device some parts go to the lower
## one and back. The part's refit is called whenever that screen's size changes, or its parent's for a part laid out in
## it, and once each time the part moved.

var _part: Node
var _refit: Callable
var _in_parent: bool
var _watched: Signal


## Follows [param part], inside the tree, calling [param refit] for it; [param in_parent] when its parent's size counts,
## not its screen's.
func _init(part: Node, refit: Callable, in_parent := false) -> void:
	_part = part
	_refit = refit
	_in_parent = in_parent
	part.tree_entered.connect(_entered)
	part.tree_exiting.connect(_leaving)
	_watch()


func _entered() -> void:
	_watch()
	# Once its children are in the tree too.
	_refit_now.call_deferred()


func _leaving() -> void:
	_watched.disconnect(_refit_now)


func _watch() -> void:
	_watched = (_part as Control).get_parent_control().resized if _in_parent else _part.get_viewport().size_changed
	_watched.connect(_refit_now)


func _refit_now() -> void:
	# Called late after a move, it may have left the tree again.
	if _part.is_inside_tree():
		_refit.call()
