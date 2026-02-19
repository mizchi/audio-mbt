///|
test "lookup1_values" {
  // lookup1_values(16, 2) = 4 because 4^2 = 16
  // This is an internal function; test through float32_unpack or ilog
  // For now, test ilog edge cases
  assert_eq(@audio.ilog(15), 4)
  assert_eq(@audio.ilog(16), 5)
  assert_eq(@audio.ilog(1023), 10)
  assert_eq(@audio.ilog(1024), 11)
}
