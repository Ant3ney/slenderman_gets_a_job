class_name Beatmap
extends RefCounted

const LANE_COUNT := 4

var times := PackedFloat64Array()
var ends := PackedFloat64Array()
var lanes := PackedInt32Array()
var markers := PackedFloat64Array()
var lane_indices: Array[Array] = [[], [], [], []]
var longest_hold := 0.0


func add_note(time: float, end: float, lane: int) -> void:
	lane_indices[lane].append(times.size())
	times.append(time)
	ends.append(end)
	lanes.append(lane)
	longest_hold = maxf(longest_hold, end - time)


func size() -> int:
	return times.size()
