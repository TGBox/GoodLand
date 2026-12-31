class_name MusicComposer
extends RefCounted

## Computes one driving loop per world: drums, a pulsing bass and a plucked melody over soft chords.

const RATE: int = 22050
## Leaves room for the effects on top of the music.
const MASTER_VOLUME: float = 0.65
const BAR_COUNT: int = 16
const STEPS_PER_BAR: int = 16

## Speed, root pitch, chord roots per bar and scale of each world.
const TEMPOS: Array[float] = [112.0, 120.0, 126.0, 116.0, 132.0]
const ROOTS: Array[float] = [55.0, 49.0, 51.91, 46.25, 43.65]
const CHORD_ROOTS: Array[Array] = [[0, 0, -4, -2], [0, 3, -4, -2], [0, 1, 0, -2], [0, 5, 3, -2], [0, -2, 3, 1]]
const SCALES: Array[Array] = [[0, 3, 5, 7, 10], [0, 2, 3, 7, 10], [0, 1, 5, 7, 8], [0, 3, 5, 7, 10], [0, 1, 3, 7, 8]]

## Sixteenth steps of one bar. A digit is a volume, a dot is silence.
const KICK: String = "9.....7.9..5...."
const TOM: String = "...5......6..5.7"
const SHAKER: String = "3.5.3.6.3.5.3.64"
const CLAP: String = "....7.......7..."
const BASS: String = "9.67..8.9.6.7.58"
## Scale degrees of the melody, one line per bar. The second half answers the first.
const MELODIES: Array[Array] = [
	["0..2..3...2.4...", "3..2..0.........", "0..2..3...4.5...", "4..3..2...0....."],
	["4.2...0.2...3...", "4.2...5...4.....", "3.2...0.2...3...", "2.0...-........."],
	["0.0.1...0.0.3...", "0.0.1...4...3...", "0.0.1...0.0.3...", "5...4.3.1......."],
	["0...4...3.2.0...", "2...4...5.......", "0...4...3.2.0...", "5.4.3.2.0......."],
	["0.0.3...2...0...", "0.0.4...3.2.....", "0.0.3...2...0...", "5.4.3...2.1.0..."],
]

var _samples: PackedFloat32Array = PackedFloat32Array()
var _hits: Dictionary[String, PackedFloat32Array] = {}
var _step_seconds: float
var _root: float


## Takes a while, so call it from a thread.
static func create_music(world: int) -> AudioStreamWAV:
	return MusicComposer.new()._compose(world)


func _compose(world: int) -> AudioStreamWAV:
	_step_seconds = 60.0 / TEMPOS[world % TEMPOS.size()] / 4.0
	_root = ROOTS[world % ROOTS.size()]
	_samples.resize(int(BAR_COUNT * STEPS_PER_BAR * _step_seconds * RATE))
	var chords: Array = CHORD_ROOTS[world % CHORD_ROOTS.size()]
	var scale: Array = SCALES[world % SCALES.size()]
	var melody: Array = MELODIES[world % MELODIES.size()]
	for bar: int in BAR_COUNT:
		var chord: int = chords[bar / 2 % chords.size()]
		_add_drums(bar)
		_add_bass(bar, chord)
		_add_chord(bar, chord)
		# The first bars of every half leave room before the melody comes in.
		if bar % 8 >= 2:
			_add_melody(bar, melody[bar % melody.size()], scale, 12 if bar >= 8 else 0)
	for i: int in _samples.size():
		_samples[i] = tanh(_samples[i]) * MASTER_VOLUME
	var stream: AudioStreamWAV = SoundSynth.to_stream(_samples, RATE)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = _samples.size()
	return stream


func _add_drums(bar: int) -> void:
	var is_break: bool = bar % 8 == 7
	for step: int in STEPS_PER_BAR:
		if not (is_break and step >= 8):
			_hit("kick", bar, step, _volume(KICK, step) * 0.45)
		_hit("tom", bar, step, _volume(TOM, step) * (0.5 if is_break else 0.3))
		_hit("shaker", bar, step, _volume(SHAKER, step) * 0.34)
		if bar >= 4:
			_hit("clap", bar, step, _volume(CLAP, step) * 0.4)


func _add_bass(bar: int, chord: int) -> void:
	for step: int in STEPS_PER_BAR:
		var octave: int = 12 if step in [3, 10, 15] else 0
		_note("bass", bar, step, chord + octave, _volume(BASS, step) * 0.3)


func _add_chord(bar: int, chord: int) -> void:
	for semitone: int in [12, 19, 24]:
		_note("pad", bar, 0, chord + semitone, 0.05)
	# Short offbeat stabs keep the harmony moving.
	for step: int in [6, 14]:
		for semitone: int in [24, 31]:
			_note("pluck", bar, step, chord + semitone, 0.13)


func _add_melody(bar: int, line: String, scale: Array, lift: int) -> void:
	for step: int in STEPS_PER_BAR:
		if not line[step].is_valid_int():
			continue
		var degree: int = line[step].to_int()
		var semitone: int = 24 + scale[degree % scale.size()] + 12 * (degree / scale.size())
		_note("pluck", bar, step, semitone, 0.4)
		_note("pluck", bar, step + 3, semitone + lift, 0.13)


func _volume(pattern: String, step: int) -> float:
	return pattern[step].to_int() / 9.0


func _hit(instrument: String, bar: int, step: int, volume: float) -> void:
	_note(instrument, bar, step, 0, volume)


## Renders every sound once and mixes copies of it, which is far cheaper than computing each note.
func _note(instrument: String, bar: int, step: int, semitone: int, volume: float) -> void:
	if volume <= 0.0:
		return
	var key: String = "%s%d" % [instrument, semitone]
	if not _hits.has(key):
		_hits[key] = _render(instrument, _root * pow(2.0, semitone / 12.0))
	var sound: PackedFloat32Array = _hits[key]
	var size: int = _samples.size()
	var first: int = int((bar * STEPS_PER_BAR + step) * _step_seconds * RATE)
	# Sounds that run past the end continue at the beginning, which makes the loop seamless.
	for i: int in sound.size():
		_samples[(first + i) % size] += sound[i] * volume


func _render(instrument: String, pitch: float) -> PackedFloat32Array:
	match instrument:
		"kick":
			return _render_drum(130.0, 42.0, 0.28)
		"tom":
			return _render_drum(210.0, 105.0, 0.22)
		"shaker":
			return _render_noise(0.05, 0.0)
		"clap":
			return _render_noise(0.14, 0.55)
		"bass":
			return _render_tone(pitch, _step_seconds * 2.2, 0.006, 1.5, [0.55, 0.7, 0.45, 0.3, 0.16])
		"pad":
			return _render_tone(pitch, _step_seconds * STEPS_PER_BAR * 1.15, 0.35, 1.0, [1.0, 0.4, 0.25])
	# Fourth harmonic on top of the fundamental sounds like a wooden bar being struck.
	return _render_tone(pitch, 0.5, 0.004, 3.5, [1.0, 0.1, 0.05, 0.3])


func _render_drum(from_hz: float, to_hz: float, seconds: float) -> PackedFloat32Array:
	var sound: PackedFloat32Array = PackedFloat32Array()
	sound.resize(int(seconds * RATE))
	var angle: float = 0.0
	for i: int in sound.size():
		var progress: float = float(i) / sound.size()
		angle += TAU * lerpf(to_hz, from_hz, exp(-progress * 9.0)) / RATE
		sound[i] = sin(angle) * pow(1.0 - progress, 2.0) * minf(i / 24.0, 1.0)
	return sound


## Smoothing from 0 (bright) to 1 (dull).
func _render_noise(seconds: float, smoothing: float) -> PackedFloat32Array:
	var sound: PackedFloat32Array = PackedFloat32Array()
	sound.resize(int(seconds * RATE))
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 11
	var value: float = 0.0
	for i: int in sound.size():
		value = lerpf(random.randf_range(-1.0, 1.0), value, smoothing)
		sound[i] = value * pow(1.0 - float(i) / sound.size(), 3.0) * minf(i / 60.0, 1.0)
	return sound


func _render_tone(pitch: float, seconds: float, attack: float, decay: float, harmonics: Array[float]) -> PackedFloat32Array:
	var sound: PackedFloat32Array = PackedFloat32Array()
	sound.resize(int(seconds * RATE))
	var step: float = TAU * pitch / RATE
	for i: int in sound.size():
		var progress: float = float(i) / sound.size()
		var value: float = 0.0
		for h: int in harmonics.size():
			value += harmonics[h] * sin(i * step * (h + 1))
		sound[i] = value * minf(i / (attack * RATE), 1.0) * pow(1.0 - progress, decay)
	return sound
