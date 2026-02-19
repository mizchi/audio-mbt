///|
/// Create a new LSB-first bit reader from bytes.
pub fn new_bit_reader(data : Bytes) -> BitReader {
  BitReader::{ data, length_bits: data.length() * 8, bit_pos: 0 }
}

///|
/// Read n bits from the bitstream (LSB-first). Returns the value.
pub fn read_bits(br : BitReader, n : Int) -> Int raise AudioError {
  if n == 0 {
    return 0
  }
  if br.bit_pos + n > br.length_bits {
    raise AudioError::DecodeFailed("read_bits: not enough bits remaining")
  }
  let mut result = 0
  for i in 0..<n {
    let byte_idx = (br.bit_pos + i) / 8
    let bit_idx = (br.bit_pos + i) % 8
    let bit = (br.data[byte_idx].to_int() >> bit_idx) & 1
    result = result | (bit << i)
  }
  br.bit_pos = br.bit_pos + n
  result
}

///|
/// Read a single bit from the bitstream.
pub fn read_bit(br : BitReader) -> Bool raise AudioError {
  if br.bit_pos >= br.length_bits {
    raise AudioError::DecodeFailed("read_bit: no bits remaining")
  }
  let byte_idx = br.bit_pos / 8
  let bit_idx = br.bit_pos % 8
  let bit = (br.data[byte_idx].to_int() >> bit_idx) & 1
  br.bit_pos = br.bit_pos + 1
  bit == 1
}

///|
/// Return the number of bits remaining in the reader.
pub fn bits_remaining(br : BitReader) -> Int {
  br.length_bits - br.bit_pos
}

///|
/// Align the bit position to the next byte boundary.
pub fn byte_align(br : BitReader) -> Unit {
  let remainder = br.bit_pos % 8
  if remainder != 0 {
    br.bit_pos = br.bit_pos + (8 - remainder)
  }
}
