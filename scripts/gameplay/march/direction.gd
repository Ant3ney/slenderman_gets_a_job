extends RefCounted

# Exchange 0 is the spoken opening and 53 is the coda.
var exchange := 0
var progress := 0.0 # Call 0..0.5, answer 0.5..1, or 0..1 across an entire dialogue scene.
var time := 0.0 # Seconds in this scene (opening, music or coda).
var z := 0.0 # Floor mark of the officer. Travel is along +Z.
var beat := 0.0 # Continuous step count. One step covers 0.64 m.
var officer := 0.0 # Jaw opening, 0..1
var ranks := 0.0
var sergeant := 0.0
var shopkeeper := 0.0
var dialogue := -1 # Opening cues 0..12, coda cues 13..23, -1 during music.
var phase := 0.0 # Fraction through the current spoken cue or vocal line.
var reduced_motion := false
var reduced_effects := false
