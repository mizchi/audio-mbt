# Changelog

## 0.1.4

- Fixed deprecation warnings on MoonBit 1.0.0-rc3. Audio types now support
  `Debug` and retain their existing `Show` support.

## 0.1.3

- Voices keep their speed however long they play. The position was a `Float`, so a
  44.1 kHz sound on a 48 kHz mixer went flat within seconds and sharp after a minute,
  and one at the rate of the mixer got stuck after 6 minutes. `Voice.position` is now
  a `Double`; `voice_position` still returns a `Float`.
- Loops of resampled voices keep their length. Every pass dropped the part of a frame
  by which it had gone past the end, so short loops lasted too long.
- Effects apply to both channels of stereo sounds. The right channel skipped them.
  `BiquadState` and `DelayState` have a new field `right`; code that writes out these
  structs instead of calling `lowpass_coefficients`, `highpass_coefficients` or
  `new_delay` has to set it to `None`.

## 0.1.0

- Bootstrap project boilerplate
