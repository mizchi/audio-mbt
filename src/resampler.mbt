///|
/// Compute the resampling ratio (source_rate / output_rate).
/// Ratio > 1.0 means downsampling, < 1.0 means upsampling.
pub fn resample_ratio(source_rate : Int, output_rate : Int) -> Float {
  Float::from_int(source_rate) / Float::from_int(output_rate)
}

///|
/// Read a resampled frame from a source at a fractional position.
pub fn resample_frame(
  quality : ResampleQuality,
  source : AudioSource,
  position : Float,
  channel : Int,
  frame_count : Int,
) -> Float {
  match quality {
    Nearest => resample_nearest(source, position, channel, frame_count)
    Linear => resample_linear(source, position, channel, frame_count)
    Cubic => resample_cubic(source, position, channel, frame_count)
  }
}

///|
fn clamp_frame(frame : Int, frame_count : Int) -> Int {
  if frame < 0 {
    0
  } else if frame >= frame_count {
    frame_count - 1
  } else {
    frame
  }
}

///|
fn resample_nearest(
  source : AudioSource,
  position : Float,
  channel : Int,
  frame_count : Int,
) -> Float {
  let frame = clamp_frame((position + 0.5).to_int(), frame_count)
  read_source_sample(source, frame, channel)
}

///|
fn resample_linear(
  source : AudioSource,
  position : Float,
  channel : Int,
  frame_count : Int,
) -> Float {
  let floor_pos = position.to_int()
  let frac = position - Float::from_int(floor_pos)
  let i0 = clamp_frame(floor_pos, frame_count)
  let i1 = clamp_frame(floor_pos + 1, frame_count)
  let s0 = read_source_sample(source, i0, channel)
  let s1 = read_source_sample(source, i1, channel)
  s0 + (s1 - s0) * frac
}

///|
fn resample_cubic(
  source : AudioSource,
  position : Float,
  channel : Int,
  frame_count : Int,
) -> Float {
  let floor_pos = position.to_int()
  let frac = position - Float::from_int(floor_pos)
  let i0 = clamp_frame(floor_pos - 1, frame_count)
  let i1 = clamp_frame(floor_pos, frame_count)
  let i2 = clamp_frame(floor_pos + 1, frame_count)
  let i3 = clamp_frame(floor_pos + 2, frame_count)
  let s0 = read_source_sample(source, i0, channel)
  let s1 = read_source_sample(source, i1, channel)
  let s2 = read_source_sample(source, i2, channel)
  let s3 = read_source_sample(source, i3, channel)
  // Hermite interpolation
  let c0 = s1
  let c1 = (s2 - s0) * 0.5
  let c2 = s0 - s1 * 2.5 + s2 * 2.0 - s3 * 0.5
  let c3 = (s3 - s0) * 0.5 + (s1 - s2) * 1.5
  ((c3 * frac + c2) * frac + c1) * frac + c0
}
