///|
test "vorbis_window symmetry" {
  // Window should be symmetric: w(i) = w(n-1-i)
  let n = 64
  for i in 0..<(n / 2) {
    let w1 = @audio.vorbis_window(i, n)
    let w2 = @audio.vorbis_window(n - 1 - i, n)
    let diff = w1 - w2
    let abs_diff = if diff >= 0.0 { diff } else { -diff }
    assert_true(abs_diff < 0.001)
  }
}

///|
test "vorbis_window boundary values" {
  let n = 32
  // Window at edges should be near 0
  let w0 = @audio.vorbis_window(0, n)
  assert_true(w0 > 0.0 && w0 < 0.2)
  // Window at center should be near 1
  let w_mid = @audio.vorbis_window(n / 2, n)
  assert_true(w_mid > 0.8)
}

///|
test "imdct basic" {
  // IMDCT of all zeros should give all zeros
  let input = Array::make(4, (0.0 : Float))
  let output = @audio.imdct(input, 8)
  assert_eq(output.length(), 8)
  for i in 0..<8 {
    let v = output[i]
    let abs_v = if v >= 0.0 { v } else { -v }
    assert_true(abs_v < 0.001)
  }
}
