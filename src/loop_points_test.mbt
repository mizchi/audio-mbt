///|
test "loop points: loop_start=10 loop_end=20 loops in range" {
  // Create a 100-frame mono buffer with ascending values
  let buf = @audio.new_audio_buffer(1, 44100, 100)
  for i in 0..<100 {
    @audio.set_sample(buf, i, 0, Float::from_int(i))
  }
  let mixer = @audio.new_mixer(
    44100,
    resample_quality=@audio.ResampleQuality::Nearest,
  )
  let voice = @audio.new_voice_with_loop(
    mixer,
    @audio.AudioSource::Buffer(buf),
    10,
    20,
    looping=true,
  )
  let _ = @audio.add_voice(mixer, voice)
  // Tick enough frames to go past loop_end and verify it wraps
  let output = FixedArray::make(200, (0.0 : Float))
  // First tick: 25 frames to go past the loop point
  @audio.tick(mixer, 25, output)
  // Voice should still be playing (it looped)
  assert_true(voice.state == @audio.VoiceState::Playing)
  // Position should have wrapped back past loop_start
  assert_true(voice.position >= 10.0)
}

///|
test "loop points: loop_end=0 uses buffer end" {
  let buf = @audio.new_audio_buffer(1, 44100, 50)
  for i in 0..<50 {
    @audio.set_sample(buf, i, 0, Float::from_int(i))
  }
  let mixer = @audio.new_mixer(
    44100,
    resample_quality=@audio.ResampleQuality::Nearest,
  )
  let voice = @audio.new_voice_with_loop(
    mixer,
    @audio.AudioSource::Buffer(buf),
    0,
    0, // 0 = use buffer end
    looping=true,
  )
  let _ = @audio.add_voice(mixer, voice)
  let output = FixedArray::make(120, (0.0 : Float))
  @audio.tick(mixer, 60, output)
  // Should still be playing (looped at buffer end)
  assert_true(voice.state == @audio.VoiceState::Playing)
}

///|
test "loop points: non-looping stops at loop_end" {
  let buf = @audio.new_audio_buffer(1, 44100, 100)
  for i in 0..<100 {
    @audio.set_sample(buf, i, 0, Float::from_int(i))
  }
  let mixer = @audio.new_mixer(
    44100,
    resample_quality=@audio.ResampleQuality::Nearest,
  )
  let voice = @audio.new_voice_with_loop(
    mixer,
    @audio.AudioSource::Buffer(buf),
    0,
    50,
    looping=false,
  )
  let _ = @audio.add_voice(mixer, voice)
  let output = FixedArray::make(200, (0.0 : Float))
  @audio.tick(mixer, 100, output)
  // Should have stopped at frame 50
  assert_true(voice.state == @audio.VoiceState::Stopped)
}

///|
/// The position inside the loop after mixing `frames` frames.
fn position_in_loop(
  source_rate : Int32,
  mixer_rate : Int32,
  loop_start : Int32,
  loop_end : Int32,
  frames : Int32,
) -> Double {
  let mixer = @audio.new_mixer(mixer_rate)
  let voice = @audio.new_voice_with_loop(
    mixer,
    @audio.AudioSource::Buffer(@audio.new_audio_buffer(1, source_rate, 200)),
    loop_start,
    loop_end,
  )
  let _ = @audio.add_voice(mixer, voice)
  @audio.tick(mixer, frames, FixedArray::make(frames * 2, (0.0 : Float)))
  // The mixer wraps when it reads the next frame, not when it moves on.
  let length = (loop_end - loop_start).to_double()
  (voice.position - loop_start.to_double()) % length
}

///|
test "loops of resampled voices keep their length" {
  // 1000 frames at 48 kHz are 918.75 of the source: 9 loops and 18.75 frames.
  let first = position_in_loop(44100, 48000, 0, 100, 1000)
  assert_true((first - 18.75).abs() < 1.0e-6, msg="at \{first}")
  // With 10 frames before the loop, 908.75 are left: 10 loops of 90 and 8.75.
  let later = position_in_loop(44100, 48000, 10, 100, 1000)
  assert_true((later - 8.75).abs() < 1.0e-6, msg="at \{later}")
}

///|
test "loops shorter than one step of a resampled voice wrap more than once" {
  // Steps of 4 in a loop of 3 frames: 5 steps are 6 loops and 2 frames.
  inspect(position_in_loop(176400, 44100, 0, 3, 5), content="2")
}
