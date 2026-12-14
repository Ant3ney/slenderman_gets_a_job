class_name ShiftRecording
extends Resource

@export var title := "There’s More to Do"
@export var audio: AudioStream
@export var credits := "Contributor credits pending"
@export var use_stems := true
@export var vocals: AudioStreamMP3
@export var instrumental: AudioStreamMP3


func has_stems() -> bool:
	return (
		use_stems and vocals != null and instrumental != null
		and not vocals.loop and not instrumental.loop
		and vocals.get_length() > 0.0 and instrumental.get_length() > 0.0
		and absf(vocals.get_length() - instrumental.get_length()) <= 0.002
	)
