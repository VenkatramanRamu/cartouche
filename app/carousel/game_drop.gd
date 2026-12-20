# SPDX-License-Identifier: GPL-3.0-or-later
class_name GameDrop
extends Node
## A game put in from the server's shelf coming down into its games, on a dual-screen device where they show under the
## boxes: waited for until its console is read again, it is the game in the middle, lifted out of sight past the lower
## screen's top edge, falling into its place.

const _FALL_S := 0.45
## How far past the top edge it starts, in heights of the screen: out of sight, whole.
const _BEYOND := 0.5

var row: ShelfRow
var _fall: Tween
## The console of the game waited for, and the games it had before.
var _to := ""
var _from := PackedStringArray()


func is_busy() -> bool:
	return _fall != null and _fall.is_running()


## Waits for a game put in [param platform_id]'s games, which were [param had].
func expect(platform_id: String, had: Array[AndroidServices.Game]) -> void:
	_to = platform_id
	_from = PackedStringArray(had.map(func(game: AndroidServices.Game) -> String: return game.id))


func waits() -> bool:
	return not _to.is_empty()


## Whether the game waited for falls among [param platform_id]'s games.
func falls_in(platform_id: String) -> bool:
	return waits() and platform_id == _to


## The game waited for, once [param library] holds it: no longer waited for then. [code]""[/code] while it does not:
## a library read for something else may come first.
func arrived_in(library: AndroidServices.Library) -> String:
	var arrived := ""
	for shelf in library.shelves:
		if shelf.platform_id == _to:
			for game in shelf.games:
				if game.id not in _from:
					arrived = game.id
	if arrived:
		forget()
	return arrived


func forget() -> void:
	_to = ""
	_from = PackedStringArray()


## The game in the middle falls into its place from out of sight above; returns once it is there.
func play() -> void:
	# Out of sight from its first frame, before the fall's.
	_lift(1.0)
	_fall = Motion.restart(self, _fall)
	_fall.tween_method(_lift, 1.0, 0.0, _FALL_S)
	await _fall.finished
	row.stand(SelectedStand.new())


## Lifted [param amount] of the way out of sight: read where the row has the game now, as it may still slide there.
func _lift(amount: float) -> void:
	var height := row.lift_out_of_view(row.selected_in_row(), _BEYOND)
	row.stand(SelectedStand.tossed(height * (1.0 - Motion.eased(Motion.Easing.EASE_OUT, 1.0 - amount)), 0.0, 0.0))
