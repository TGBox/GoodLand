class_name SoundFactory
extends RefCounted

## Creates all sounds and the music in code, so the game needs no audio files.

const SAMPLE_RATE: int = 22050
const MUSIC_RATE: int = 11025
const CHORD_SECONDS: float = 4.0
## Four chords of a calm minor loop, as semitones above the root note.
const CHORDS: Array[Array] = [[0, 7, 12, 15], [-4, 3, 8, 12], [-9, 3, 7, 10], [-2, 5, 10, 14]]
const MELODY: Array[int] = [15, 19, 22, 19, 12, 15, 20, 15, 10, 15, 19, 15, 14, 17, 22, 17]
const ROOT_FREQUENCY: float = 110.0


static func create_effects() -> Dictionary[StringName, AudioStreamWAV]:
	return {
		&"flap": _create_noise(0.09, 0.16, 0.12),
		&"collect": _create_notes([660.0, 990.0], 0.09, 0.3),
		&"power_up": _create_notes([440.0, 554.0, 740.0], 0.08, 0.3),
		&"lost": _create_sweep(300.0, 70.0, 0.28, 0.4),
		&"checkpoint": _create_notes([523.0, 784.0], 0.16, 0.25),
		&"rescued": _create_notes([784.0, 1175.0], 0.07, 0.25),
		&"finished": _create_notes([523.0, 659.0, 784.0, 1047.0], 0.15, 0.3),
		&"failed": _create_notes([330.0, 262.0, 196.0], 0.18, 0.3),
		&"click": _create_notes([520.0], 0.05, 0.2),
	}


## Soft pads with a sparse plucked melody. Takes a moment, so call it from a worker thread.
static func create_music() -> AudioStreamWAV:
	var chord_samples: int = int(CHORD_SECONDS * MUSIC_RATE)
	var total: int = chord_samples * CHORDS.size()
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(total)
	for chord: int in CHORDS.size():
		for semitones: int in CHORDS[chord]:
			_add_pad(samples, chord * chord_samples, chord_samples, _to_frequency(semitones))
	var note_samples: int = total / MELODY.size()
	for note: int in MELODY.size():
		_add_pluck(samples, note * note_samples, _to_frequency(MELODY[note] + 12))
	var stream: AudioStreamWAV = _to_stream(samples, MUSIC_RATE)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = total
	return stream


static func _to_frequency(semitones: int) -> float:
	return ROOT_FREQUENCY * pow(2.0, semitones / 12.0)


## Pads overlap into the next chord and wrap around, so the loop has no gap.
static func _add_pad(samples: PackedFloat32Array, start: int, length: int, frequency: float) -> void:
	var full: int = length * 3 / 2
	var step: float = TAU * frequency / MUSIC_RATE
	for i: int in full:
		var envelope: float = sin(PI * i / full)
		var value: float = sin(i * step) + 0.4 * sin(i * step * 2.003)
		var index: int = (start + i) % samples.size()
		samples[index] += value * envelope * envelope * 0.055


static func _add_pluck(samples: PackedFloat32Array, start: int, frequency: float) -> void:
	var step: float = TAU * frequency / MUSIC_RATE
	for i: int in int(1.6 * MUSIC_RATE):
		var value: float = sin(i * step) * exp(-3.0 * i / MUSIC_RATE) * minf(i / 60.0, 1.0)
		var index: int = (start + i) % samples.size()
		samples[index] += value * 0.09


static func _create_notes(frequencies: Array[float], note_seconds: float, volume: float) -> AudioStreamWAV:
	var note_length: int = int(note_seconds * SAMPLE_RATE)
	var tail: int = int(0.25 * SAMPLE_RATE)
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(note_length * frequencies.size() + tail)
	for note: int in frequencies.size():
		var step: float = TAU * frequencies[note] / SAMPLE_RATE
		for i: int in note_length + tail:
			var fade: float = 1.0 - float(i) / (note_length + tail)
			samples[note * note_length + i] += sin(i * step) * fade * fade * minf(i / 80.0, 1.0) * volume
	return _to_stream(samples, SAMPLE_RATE)


static func _create_sweep(from: float, to: float, seconds: float, volume: float) -> AudioStreamWAV:
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(int(seconds * SAMPLE_RATE))
	var angle: float = 0.0
	for i: int in samples.size():
		var progress: float = float(i) / samples.size()
		angle += TAU * lerpf(from, to, progress) / SAMPLE_RATE
		samples[i] = (sin(angle) + 0.3 * sin(angle * 2.7)) * (1.0 - progress) * volume
	return _to_stream(samples, SAMPLE_RATE)


## Low-passed noise puff. Smaller smoothing values sound darker.
static func _create_noise(seconds: float, smoothing: float, volume: float) -> AudioStreamWAV:
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 1
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(int(seconds * SAMPLE_RATE))
	var value: float = 0.0
	for i: int in samples.size():
		value = lerpf(value, random.randf_range(-1.0, 1.0), smoothing)
		samples[i] = value * sin(PI * i / samples.size()) * volume * 4.0
	return _to_stream(samples, SAMPLE_RATE)


static func _to_stream(samples: PackedFloat32Array, rate: int) -> AudioStreamWAV:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i: int in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = bytes
	return stream
