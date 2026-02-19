///|
/// Read a little-endian unsigned 16-bit integer from bytes at offset.
pub fn read_u16le(bytes : Bytes, offset : Int) -> Int {
  bytes[offset].to_int() | (bytes[offset + 1].to_int() << 8)
}

///|
/// Read a little-endian unsigned 32-bit integer from bytes at offset.
pub fn read_u32le(bytes : Bytes, offset : Int) -> Int {
  bytes[offset].to_int() |
  (bytes[offset + 1].to_int() << 8) |
  (bytes[offset + 2].to_int() << 16) |
  (bytes[offset + 3].to_int() << 24)
}

///|
/// Read a little-endian signed 16-bit integer from bytes at offset.
pub fn read_i16le(bytes : Bytes, offset : Int) -> Int {
  let v = read_u16le(bytes, offset)
  if v >= 0x8000 {
    v - 0x10000
  } else {
    v
  }
}
