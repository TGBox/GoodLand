class_name Oscillation
extends RefCounted

## Pure timing curves for moving obstacles. All results run from 0 (rest) to 1 (full travel).

## Shares of one slam cycle: waiting, striking, holding. The rest is the slow return.
const SLAM_WAIT: float = 0.45
const SLAM_STRIKE: float = 0.12
const SLAM_HOLD: float = 0.13


## Smooth back and forth.
static func swing(time: float, period: float, phase: float) -> float:
	if period <= 0.0:
		return 0.0
	return 0.5 - 0.5 * cos(TAU * (time / period + phase))


## Waits, strikes fast, holds and returns slowly, so players can read the rhythm.
static func slam(time: float, period: float, phase: float) -> float:
	if period <= 0.0:
		return 0.0
	var progress: float = fposmod(time / period + phase, 1.0)
	if progress < SLAM_WAIT:
		return 0.0
	progress -= SLAM_WAIT
	if progress < SLAM_STRIKE:
		return pow(progress / SLAM_STRIKE, 2.0)
	progress -= SLAM_STRIKE
	if progress < SLAM_HOLD:
		return 1.0
	progress -= SLAM_HOLD
	return 1.0 - smoothstep(0.0, 1.0, progress / (1.0 - SLAM_WAIT - SLAM_STRIKE - SLAM_HOLD))
