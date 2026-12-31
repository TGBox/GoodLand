class_name SoundSynth
extends RefCounted

## Computes all sounds and music from scratch, so the game ships without any audio files.

const EFFECT_RATE: int = 22050
const MUSIC_RATE: int = 16000
const CHORD_SECONDS: float = 6.0
const NOTES_PER_CHORD: int = 6

## Chords as semitones above the root, one progression per world.
const PROGRESSIONS: Array[Array] = [
	[[0, 7, 16], [-3, 4, 12], [5, 12, 21], [-5, 7, 14]],
	[[0, 7, 15], [-4, 8, 12], [3, 10, 19], [-2, 5, 14]],
	[[0, 7, 14], [1, 8, 13], [-4, 3, 12], [-2, 7, 10]],
]
const ROOTS: Array[float] = [130.81, 110.0, 98.0]


## Tone that glides between two pitches and fades out. Noise is mixed in from 0 to 1.
static func create_tone(from_hz: float, to_hz: float, seconds: float, volume: float, noise: float = 0.0) -> AudioStreamWAV:
	var count: int = int(seconds * EFFECT_RATE)
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(count)
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 7
	var angle: float = 0.0
	var smooth_noise: float = 0.0
	for i: int in count:
		var progress: float = float(i) / count
		angle += TAU * lerpf(from_hz, to_hz, progress) / EFFECT_RATE
		smooth_noise = lerpf(smooth_noise, random.randf_range(-1.0, 1.0), 0.25)
		var tone: float = sin(angle) + 0.3 * sin(angle * 2.0)
		var envelope: float = minf(progress * 30.0, 1.0) * pow(1.0 - progress, 2.0)
		samples[i] = lerpf(tone, smooth_noise * 2.0, noise) * envelope * volume
	return to_stream(samples, EFFECT_RATE)


## Plays several notes one after another, each ringing into the next.
static func create_chime(pitches: Array[float], step_seconds: float, volume: float) -> AudioStreamWAV:
	var ring_seconds: float = 0.6
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(int((step_seconds * pitches.size() + ring_seconds) * EFFECT_RATE))
	for i: int in pitches.size():
		_add_note(samples, EFFECT_RATE, i * step_seconds, ring_seconds, pitches[i], volume, 0.01)
	return to_stream(samples, EFFECT_RATE)


## Quiet looping ambience with slow chords and sparse plucks. Takes a while, so call it from a thread.
static func create_music(world: int) -> AudioStreamWAV:
	var progression: Array = PROGRESSIONS[world % PROGRESSIONS.size()]
	var root: float = ROOTS[world % ROOTS.size()]
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(int(progression.size() * CHORD_SECONDS * MUSIC_RATE))
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 40 + world
	for i: int in progression.size():
		var chord: Array = progression[i]
		var start: float = i * CHORD_SECONDS
		for semitone: int in chord:
			_add_note(samples, MUSIC_RATE, start, CHORD_SECONDS * 1.4, _pitch(root, semitone), 0.1, 1.8)
		for step: int in NOTES_PER_CHORD:
			if random.randf() < 0.3:
				continue
			var note: int = chord[random.randi_range(0, chord.size() - 1)] + 12 * random.randi_range(1, 2)
			var beat: float = start + step * CHORD_SECONDS / NOTES_PER_CHORD
			_add_note(samples, MUSIC_RATE, beat, 1.6, _pitch(root, note), 0.07, 0.01)
	var stream: AudioStreamWAV = to_stream(samples, MUSIC_RATE)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = samples.size()
	return stream


static func to_stream(samples: PackedFloat32Array, mix_rate: int) -> AudioStreamWAV:
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples.size() * 2)
	for i: int in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = mix_rate
	stream.data = data
	return stream


static func _pitch(root: float, semitones: int) -> float:
	return root * pow(2.0, semitones / 12.0)


## Notes that run past the end continue at the beginning, which makes loops seamless.
static func _add_note(
	samples: PackedFloat32Array, mix_rate: int, start: float, seconds: float, pitch: float, volume: float, attack: float
) -> void:
	var first: int = int(start * mix_rate)
	var count: int = int(seconds * mix_rate)
	var size: int = samples.size()
	var step: float = TAU * pitch / mix_rate
	for i: int in count:
		var progress: float = float(i) / count
		var envelope: float = minf(progress * seconds / attack, 1.0) * (1.0 - progress) * (1.0 - progress)
		samples[(first + i) % size] += (sin(i * step) + 0.35 * sin(i * step * 2.003)) * envelope * volume
