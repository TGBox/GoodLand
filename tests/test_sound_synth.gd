extends RefCounted

## Unit tests for the computed sounds.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_tone_has_expected_length_and_sound() -> bool:
	var stream: AudioStreamWAV = SoundSynth.create_tone(400.0, 200.0, 0.1, 0.5)
	return _assert_true(absf(stream.get_length() - 0.1) < 0.01, "Tone must last as long as asked") and _assert_true(stream.data.count(0) < stream.data.size() / 2, "Tone must not be silent")


func test_samples_are_clamped() -> bool:
	var stream: AudioStreamWAV = SoundSynth.to_stream(PackedFloat32Array([5.0, -5.0]), 22050)
	return _assert_true(stream.data.decode_s16(0) == 32767 and stream.data.decode_s16(2) == -32767, "Loud samples must not wrap around")
