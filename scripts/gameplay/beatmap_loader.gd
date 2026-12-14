class_name BeatmapLoader
extends RefCounted

var error := ""


func load_file(path: String, duration: float) -> Beatmap:
	error = ""
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		error = "Could not open the chart at %s." % path
		return null

	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		error = "Invalid chart JSON at line %d: %s" % [json.get_error_line(), json.get_error_message()]
		return null
	return read_chart(json.data, duration)


func read_chart(data: Variant, duration: float) -> Beatmap:
	error = ""
	if not data is Dictionary or not data.get("notes") is Array:
		error = "The chart needs a notes array."
		return null
	if data.get("schema_version", 1) != 1 or data.get("time_unit", "seconds") != "seconds":
		error = "The chart needs version 1 timestamps in seconds."
		return null
	if data.get("lane_count", Beatmap.LANE_COUNT) != Beatmap.LANE_COUNT or data.get("lane_index_base", 0) != 0:
		error = "The chart needs four lanes numbered from zero."
		return null
	if not is_finite(duration) or duration <= 0.0:
		error = "The recording must have a positive duration."
		return null

	var notes: Array[Dictionary] = []
	var ids: Dictionary = {}
	for value: Variant in data["notes"]:
		if not value is Dictionary:
			error = "Every chart note must be an object."
			return null
		var row: Dictionary = value
		var time := _number(row.get("time"))
		var lane := _number(row.get("lane"))
		var length := _number(row.get("duration", 0.0))
		if not is_finite(time) or not is_finite(lane) or not is_finite(length):
			error = "Note %d needs numeric time, lane and duration values." % (notes.size() + 1)
			return null
		if time < 0.0 or time >= duration or lane != floorf(lane) or lane < 0 or lane >= Beatmap.LANE_COUNT:
			error = "Note %d has a time outside the recording or an invalid lane." % (notes.size() + 1)
			return null
		if length < 0.0 or time + length > duration:
			error = "Note %d has a sustain outside the recording." % (notes.size() + 1)
			return null
		var kind: Variant = row.get("type", "hold" if length > 0.0 else "tap")
		if kind != ("hold" if length > 0.0 else "tap"):
			error = "Note %d has a type that does not match its duration." % (notes.size() + 1)
			return null
		if row.has("id"):
			var id: Variant = row["id"]
			if not id is String or id.is_empty() or ids.has(id):
				error = "Note %d has an invalid or repeated ID." % (notes.size() + 1)
				return null
			ids[id] = true
		notes.append({"time": time, "end": time + length, "lane": int(lane)})

	if notes.is_empty():
		error = "The chart contains no notes."
		return null

	notes.sort_custom(_time_order)
	var chart := Beatmap.new()
	var previous_head := PackedFloat64Array([-1.0, -1.0, -1.0, -1.0])
	var previous_end := PackedFloat64Array([-1.0, -1.0, -1.0, -1.0])
	for note in notes:
		var lane: int = note["lane"]
		var time: float = note["time"]
		var end: float = note["end"]
		if time == previous_head[lane] or time < previous_end[lane]:
			error = "Overlapping notes on lane %d at %.3f seconds." % [lane + 1, time]
			return null
		chart.add_note(time, end, lane)
		previous_head[lane] = time
		previous_end[lane] = end

	var markers: Variant = data.get("beat_markers", [])
	if not markers is Array:
		error = "Beat markers must be an array of timestamps."
		return null
	for entry: Variant in markers:
		var marker := _number(entry)
		if not is_finite(marker) or marker < 0.0 or marker > duration:
			error = "A beat marker falls outside the recording."
			return null
		chart.markers.append(marker)
	chart.markers.sort()
	return chart


func _number(value: Variant) -> float:
	if value is float or value is int:
		return float(value)
	return NAN


func _time_order(left: Dictionary, right: Dictionary) -> bool:
	if left["time"] == right["time"]:
		return left["lane"] < right["lane"]
	return left["time"] < right["time"]
