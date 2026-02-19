///|
test "bitreader LSB-first read_bits" {
  // Byte 0xB1 = 10110001
  // LSB-first: bits 0,1,2 = 1,0,0 = 0b001 = 1
  let data = Bytes::from_array([b'\xB1'])
  let br = @audio.new_bit_reader(data)
  let v = @audio.read_bits(br, 3)
  assert_eq(v, 1)
}

///|
test "bitreader read_bits multi-byte" {
  let data = Bytes::from_array([b'\xFF', b'\x00'])
  let br = @audio.new_bit_reader(data)
  let v = @audio.read_bits(br, 8)
  assert_eq(v, 255)
  let v2 = @audio.read_bits(br, 8)
  assert_eq(v2, 0)
}

///|
test "bitreader read_bits across byte boundary" {
  // 0xAB = 10101011, 0xCD = 11001101
  // Read 12 bits LSB-first: bits 0-7 from byte0 = 0xAB = 171
  // bits 8-11 from byte1 bits 0-3 = low nibble of 0xCD = 0xD = 13
  // result = 171 | (13 << 8) = 0xDAB
  let data = Bytes::from_array([b'\xAB', b'\xCD'])
  let br = @audio.new_bit_reader(data)
  let v = @audio.read_bits(br, 12)
  assert_eq(v, 0xDAB)
}

///|
test "bitreader read_bit" {
  let data = Bytes::from_array([b'\x05']) // 00000101
  let br = @audio.new_bit_reader(data)
  assert_true(@audio.read_bit(br) == true) // bit 0 = 1
  assert_true(@audio.read_bit(br) == false) // bit 1 = 0
  assert_true(@audio.read_bit(br) == true) // bit 2 = 1
  assert_true(@audio.read_bit(br) == false) // bit 3 = 0
}

///|
test "bitreader bits_remaining" {
  let data = Bytes::from_array([b'\x00', b'\x00'])
  let br = @audio.new_bit_reader(data)
  assert_eq(@audio.bits_remaining(br), 16)
  @audio.read_bits(br, 5) |> ignore
  assert_eq(@audio.bits_remaining(br), 11)
}

///|
test "bitreader byte_align" {
  let data = Bytes::from_array([b'\xFF', b'\xAB'])
  let br = @audio.new_bit_reader(data)
  @audio.read_bits(br, 3) |> ignore
  @audio.byte_align(br)
  assert_eq(@audio.bits_remaining(br), 8)
  let v = @audio.read_bits(br, 8)
  assert_eq(v, 0xAB)
}

///|
test "bitreader read_bits error on overflow" {
  let data = Bytes::from_array([b'\xFF'])
  let br = @audio.new_bit_reader(data)
  let mut caught = false
  try @audio.read_bits(br, 9) |> ignore catch {
    @audio.AudioError::DecodeFailed(_) => caught = true
    _ => ()
  }
  assert_true(caught)
}

///|
test "bitreader read zero bits" {
  let data = Bytes::from_array([b'\xFF'])
  let br = @audio.new_bit_reader(data)
  let v = @audio.read_bits(br, 0)
  assert_eq(v, 0)
  assert_eq(@audio.bits_remaining(br), 8)
}
