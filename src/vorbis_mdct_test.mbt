///|
test "imdct impulse response" {
  // Single impulse at DC should produce constant output
  let input : Array[Float] = [1.0, 0.0, 0.0, 0.0]
  let output = @audio.imdct(input, 8)
  assert_eq(output.length(), 8)
  // Output should not be all zeros
  let mut max_val : Float = 0.0
  for i in 0..<8 {
    let v = output[i]
    let abs_v = if v >= 0.0 { v } else { -v }
    if abs_v > max_val {
      max_val = abs_v
    }
  }
  assert_true(max_val > 0.01)
}

///|
test "apply_vorbis_window" {
  let data : Array[Float] = Array::make(8, (1.0 : Float))
  @audio.apply_vorbis_window(data, 8)
  // After windowing, edges should be attenuated
  assert_true(data[0] < 0.5)
  assert_true(data[7] < 0.5)
  // Middle should be closer to 1
  assert_true(data[3] > 0.5)
  assert_true(data[4] > 0.5)
}
