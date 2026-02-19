///|
test "ilog basic values" {
  assert_eq(@audio.ilog(0), 0)
  assert_eq(@audio.ilog(1), 1)
  assert_eq(@audio.ilog(2), 2)
  assert_eq(@audio.ilog(3), 2)
  assert_eq(@audio.ilog(4), 3)
  assert_eq(@audio.ilog(255), 8)
  assert_eq(@audio.ilog(256), 9)
}

///|
test "bit_reverse" {
  assert_eq(@audio.bit_reverse(0b1010, 4), 0b0101)
  assert_eq(@audio.bit_reverse(0b1100, 4), 0b0011)
  assert_eq(@audio.bit_reverse(0b1, 8), 0b10000000)
  assert_eq(@audio.bit_reverse(0, 4), 0)
}

///|
test "float32_unpack basic" {
  // Simple test: value 0 should give 0
  let result = @audio.float32_unpack(0)
  assert_true(result < 0.001 && result > -0.001)
}
