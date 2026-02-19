///|
test "resample_ratio identity" {
  let ratio = @audio.resample_ratio(44100, 44100)
  let tol : Float = 0.0001
  assert_true(Float::is_close(ratio, 1.0, absolute_tolerance=tol))
}

///|
test "resample_ratio upsample" {
  let ratio = @audio.resample_ratio(22050, 44100)
  let tol : Float = 0.0001
  assert_true(Float::is_close(ratio, 0.5, absolute_tolerance=tol))
}

///|
test "resample_ratio downsample" {
  let ratio = @audio.resample_ratio(88200, 44100)
  let tol : Float = 0.0001
  assert_true(Float::is_close(ratio, 2.0, absolute_tolerance=tol))
}

///|
test "resample identity (44100->44100) matches direct read" {
  let buf = @audio.new_audio_buffer(1, 44100, 4)
  @audio.set_sample(buf, 0, 0, 0.1)
  @audio.set_sample(buf, 1, 0, 0.4)
  @audio.set_sample(buf, 2, 0, 0.9)
  @audio.set_sample(buf, 3, 0, -0.2)
  let src = @audio.AudioSource::Buffer(buf)
  let tol : Float = 0.0001
  // At integer positions, Linear should match direct sample
  for i in 0..<4 {
    let pos = Float::from_int(i)
    let resampled = @audio.resample_frame(@audio.Linear, src, pos, 0, 4)
    let direct = @audio.read_source_sample(src, i, 0)
    assert_true(Float::is_close(resampled, direct, absolute_tolerance=tol))
  }
}

///|
test "resample linear upsample (22050->44100)" {
  // 2 frames [0.0, 1.0] upsampled 2x should give [0.0, 0.5, 1.0, 1.0(clamped)]
  let buf = @audio.new_audio_buffer(1, 22050, 2)
  @audio.set_sample(buf, 0, 0, 0.0)
  @audio.set_sample(buf, 1, 0, 1.0)
  let src = @audio.AudioSource::Buffer(buf)
  let tol : Float = 0.0001
  // position 0.0 -> sample 0.0
  let s0 = @audio.resample_frame(@audio.Linear, src, 0.0, 0, 2)
  assert_true(Float::is_close(s0, 0.0, absolute_tolerance=tol))
  // position 0.5 -> interpolated 0.5
  let s1 = @audio.resample_frame(@audio.Linear, src, 0.5, 0, 2)
  assert_true(Float::is_close(s1, 0.5, absolute_tolerance=tol))
  // position 1.0 -> sample 1.0
  let s2 = @audio.resample_frame(@audio.Linear, src, 1.0, 0, 2)
  assert_true(Float::is_close(s2, 1.0, absolute_tolerance=tol))
}

///|
test "resample boundary clamp no panic" {
  let buf = @audio.new_audio_buffer(1, 44100, 2)
  @audio.set_sample(buf, 0, 0, 0.5)
  @audio.set_sample(buf, 1, 0, 1.0)
  let src = @audio.AudioSource::Buffer(buf)
  // Should not panic even with out-of-range positions
  let _ = @audio.resample_frame(@audio.Nearest, src, -1.0, 0, 2)
  let _ = @audio.resample_frame(@audio.Linear, src, 10.0, 0, 2)
  let _ = @audio.resample_frame(@audio.Cubic, src, -2.0, 0, 2)
  let _ = @audio.resample_frame(@audio.Cubic, src, 100.0, 0, 2)
}

///|
test "resample nearest" {
  let buf = @audio.new_audio_buffer(1, 44100, 3)
  @audio.set_sample(buf, 0, 0, 0.0)
  @audio.set_sample(buf, 1, 0, 1.0)
  @audio.set_sample(buf, 2, 0, 0.5)
  let src = @audio.AudioSource::Buffer(buf)
  let tol : Float = 0.0001
  // position 0.3 -> nearest is frame 0
  let s0 = @audio.resample_frame(@audio.Nearest, src, 0.3, 0, 3)
  assert_true(Float::is_close(s0, 0.0, absolute_tolerance=tol))
  // position 0.6 -> nearest is frame 1
  let s1 = @audio.resample_frame(@audio.Nearest, src, 0.6, 0, 3)
  assert_true(Float::is_close(s1, 1.0, absolute_tolerance=tol))
}

///|
test "mixer tick with resampled voice (identity)" {
  // Same sample rate: resampling should not change output
  let buf = @audio.new_audio_buffer(1, 44100, 2)
  @audio.set_sample(buf, 0, 0, 1.0)
  @audio.set_sample(buf, 1, 0, 0.5)
  let mixer = @audio.new_mixer(44100)
  let voice = @audio.new_voice_from_buffer(mixer, buf)
  let _ = @audio.add_voice(mixer, voice)
  let output = FixedArray::make(4, (0.0 : Float))
  @audio.tick(mixer, 2, output)
  let tol : Float = 0.001
  assert_true(Float::is_close(output[0], 0.7071, absolute_tolerance=tol))
  assert_true(Float::is_close(output[2], 0.3536, absolute_tolerance=tol))
}
