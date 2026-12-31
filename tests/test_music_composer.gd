extends RefCounted

## Unit tests for the computed music.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_music_loops_and_never_clips() -> bool:
	var stream: AudioStreamWAV = MusicComposer.create_music(0)
	var peak: int = 0
	for i: int in range(0, stream.data.size(), 2):
		peak = maxi(peak, absi(stream.data.decode_s16(i)))
	return (
		_assert_true(stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and stream.loop_end == stream.data.size() / 2, "The whole track must loop")
		and _assert_true(stream.get_length() > 30.0, "The track must be long enough not to wear out")
		and _assert_true(peak > 12000 and peak < 32500, "The track must be loud enough without clipping: %d" % peak)
	)


func test_patterns_fill_the_bar() -> bool:
	var patterns: Array[String] = [MusicComposer.KICK, MusicComposer.TOM, MusicComposer.SHAKER, MusicComposer.CLAP, MusicComposer.BASS]
	for melody: Array in MusicComposer.MELODIES:
		patterns.append_array(melody)
	for pattern: String in patterns:
		if not _assert_true(pattern.length() == MusicComposer.STEPS_PER_BAR, "Pattern must have one sign per step: %s" % pattern):
			return false
	return true
