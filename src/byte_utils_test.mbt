///|
test "read_u16le" {
  // 0x0201 = 513
  let bytes = Bytes::from_array([b'\x01', b'\x02'])
  inspect(@audio.read_u16le(bytes, 0), content="513")
}

///|
test "read_u16le max" {
  // 0xFFFF = 65535
  let bytes = Bytes::from_array([b'\xFF', b'\xFF'])
  inspect(@audio.read_u16le(bytes, 0), content="65535")
}

///|
test "read_u32le" {
  // 0x04030201 = 67305985
  let bytes = Bytes::from_array([b'\x01', b'\x02', b'\x03', b'\x04'])
  inspect(@audio.read_u32le(bytes, 0), content="67305985")
}

///|
test "read_u32le with offset" {
  let bytes = Bytes::from_array([
    b'\x00', b'\x00', b'\x01', b'\x02', b'\x03', b'\x04',
  ])
  inspect(@audio.read_u32le(bytes, 2), content="67305985")
}

///|
test "read_i16le positive" {
  // 0x7FFF = 32767
  let bytes = Bytes::from_array([b'\xFF', b'\x7F'])
  inspect(@audio.read_i16le(bytes, 0), content="32767")
}

///|
test "read_i16le negative" {
  // 0x8000 = -32768
  let bytes = Bytes::from_array([b'\x00', b'\x80'])
  inspect(@audio.read_i16le(bytes, 0), content="-32768")
}

///|
test "read_i16le minus one" {
  // 0xFFFF = -1
  let bytes = Bytes::from_array([b'\xFF', b'\xFF'])
  inspect(@audio.read_i16le(bytes, 0), content="-1")
}

///|
test "read_i16le zero" {
  let bytes = Bytes::from_array([b'\x00', b'\x00'])
  inspect(@audio.read_i16le(bytes, 0), content="0")
}
