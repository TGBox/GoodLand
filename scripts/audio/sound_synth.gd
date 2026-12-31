class_name SoundSynth
extends RefCounted

## Computes all sound effects from scratch, so the game ships without any audio files.

const EFFECT_RATE: int = 22050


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


static func _add_note(
	samples: PackedFloat32Array, mix_rate: int, start: float, seconds: float, pitch: float, volume: float, attack: float
) -> void:
	var first: int = int(start * mix_rate)
	var count: int = mini(int(seconds * mix_rate), samples.size() - first)
	var step: float = TAU * pitch / mix_rate
	for i: int in count:
		var progress: float = float(i) / count
		var envelope: float = minf(progress * seconds / attack, 1.0) * (1.0 - progress) * (1.0 - progress)
		samples[first + i] += (sin(i * step) + 0.35 * sin(i * step * 2.003)) * envelope * volume
