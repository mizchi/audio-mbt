///|
/// Create a new stereo mixer at the given sample rate.
pub fn new_mixer(sample_rate : Int) -> Mixer {
  Mixer::{ voices: [], master_gain: 1.0, channels: 2, sample_rate }
}

///|
/// Create a new voice from an audio buffer.
pub fn new_voice(
  source : AudioBuffer,
  gain? : Float = 1.0,
  pan? : Float = 0.0,
  looping? : Bool = false,
) -> Voice {
  Voice::{ source, position: 0, gain, pan, state: VoiceState::Playing, looping }
}

///|
/// Add a voice to the mixer. Returns the voice index.
pub fn add_voice(mixer : Mixer, voice : Voice) -> Int {
  let idx = mixer.voices.length()
  mixer.voices.push(voice)
  idx
}

///|
/// Compute constant-power pan gains for left and right channels.
/// pan: -1.0 (full left) to 1.0 (full right), 0.0 = center.
pub fn pan_gains(pan : Float) -> (Float, Float) {
  // Map pan [-1, 1] to angle [0, pi/2]
  let half_pi = Float::from_double(@math.PI / 2.0)
  let angle = (pan + 1.0) * 0.5 * half_pi
  let left = @math.cosf(angle)
  let right = @math.sinf(angle)
  (left, right)
}

///|
/// Mix all playing voices into the output buffer for the given number of frames.
/// Output is interleaved stereo (2 channels). Buffer must have length >= frames * 2.
pub fn tick(mixer : Mixer, frames : Int, output : FixedArray[Float]) -> Unit {
  // Zero the output buffer
  output.fill(0.0, end=frames * 2)
  for voice in mixer.voices {
    if voice.state != VoiceState::Playing {
      continue
    }
    let src = voice.source
    let src_channels = src.channels
    let src_frames = frame_count(src)
    let (pan_l, pan_r) = pan_gains(voice.pan)
    let voice_gain = voice.gain
    for f in 0..<frames {
      if voice.position >= src_frames {
        if voice.looping {
          voice.position = 0
        } else {
          voice.state = VoiceState::Stopped
          break
        }
      }
      let sample_l = get_sample(src, voice.position, 0) * voice_gain * pan_l
      let sample_r = if src_channels >= 2 {
        get_sample(src, voice.position, 1) * voice_gain * pan_r
      } else {
        // mono: use same sample for right channel
        get_sample(src, voice.position, 0) * voice_gain * pan_r
      }
      let out_idx = f * 2
      output[out_idx] = output[out_idx] + sample_l
      output[out_idx + 1] = output[out_idx + 1] + sample_r
      voice.position = voice.position + 1
    }
  }
  // Apply master gain
  if mixer.master_gain != 1.0 {
    for i in 0..<(frames * 2) {
      output[i] = output[i] * mixer.master_gain
    }
  }
}

///|
/// Remove stopped voices from the mixer.
pub fn collect_stopped(mixer : Mixer) -> Unit {
  mixer.voices = mixer.voices.filter(fn(v) { v.state != VoiceState::Stopped })
}
