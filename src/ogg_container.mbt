///|
/// Create a new OGG demuxer from raw bytes.
pub fn new_ogg_demuxer(data : Bytes) -> OggDemuxer {
  OggDemuxer::{ data, offset: 0, current_packet: [] }
}

///|
/// Read the next OGG page from the demuxer.
fn read_ogg_page(demuxer : OggDemuxer) -> OggPage raise AudioError {
  let data = demuxer.data
  let off = demuxer.offset
  // Check sync pattern "OggS"
  if off + 27 > data.length() {
    raise AudioError::DecodeFailed("OGG: unexpected end of data")
  }
  if data[off].to_int() != 0x4F ||
    data[off + 1].to_int() != 0x67 ||
    data[off + 2].to_int() != 0x67 ||
    data[off + 3].to_int() != 0x53 {
    raise AudioError::DecodeFailed("OGG: invalid sync pattern")
  }
  let _version = read_u8(data, off + 4)
  let header_type = read_u8(data, off + 5)
  let granule_position = read_u64le(data, off + 6)
  let serial_number = read_u32le(data, off + 14)
  let page_sequence = read_u32le(data, off + 18)
  let num_segments = read_u8(data, off + 26)
  if off + 27 + num_segments > data.length() {
    raise AudioError::DecodeFailed("OGG: truncated segment table")
  }
  // Read segment table
  let segment_sizes : Array[Int] = []
  let mut data_size = 0
  for i in 0..<num_segments {
    let seg_size = read_u8(data, off + 27 + i)
    segment_sizes.push(seg_size)
    data_size = data_size + seg_size
  }
  let header_size = 27 + num_segments
  if off + header_size + data_size > data.length() {
    raise AudioError::DecodeFailed("OGG: truncated page data")
  }
  // Extract segments as individual byte arrays
  let segments : Array[Bytes] = []
  let mut seg_offset = off + header_size
  for i in 0..<num_segments {
    let seg_size = segment_sizes[i]
    if seg_size > 0 {
      let arr : Array[Byte] = []
      for j in 0..<seg_size {
        arr.push(data[seg_offset + j])
      }
      segments.push(Bytes::from_array(arr))
    } else {
      segments.push(Bytes::from_array([]))
    }
    seg_offset = seg_offset + seg_size
  }
  demuxer.offset = off + header_size + data_size
  OggPage::{
    header_type,
    granule_position,
    serial_number,
    page_sequence,
    segments,
  }
}

///|
/// Concatenate multiple byte arrays into one.
fn concat_bytes(parts : Array[Bytes]) -> Bytes {
  let arr : Array[Byte] = []
  for part in parts {
    for i in 0..<part.length() {
      arr.push(part[i])
    }
  }
  Bytes::from_array(arr)
}

///|
/// Read the next complete Vorbis packet from the OGG stream.
/// Packets can span multiple segments (255-byte segments continue, <255 terminates).
pub fn next_packet(demuxer : OggDemuxer) -> Bytes? raise AudioError {
  let mut packet_parts : Array[Bytes] = demuxer.current_packet
  demuxer.current_packet = []
  while true {
    if demuxer.offset >= demuxer.data.length() {
      if packet_parts.length() > 0 {
        let result = concat_bytes(packet_parts)
        return Some(result)
      }
      return None
    }
    let page = read_ogg_page(demuxer)
    for i, seg in page.segments {
      packet_parts.push(seg)
      let seg_size = seg.length()
      if seg_size < 255 {
        let packet = concat_bytes(packet_parts)
        packet_parts = []
        if i + 1 < page.segments.length() {
          let remaining : Array[Bytes] = []
          for j in (i + 1)..<page.segments.length() {
            remaining.push(page.segments[j])
          }
          demuxer.current_packet = remaining
          return Some(packet)
        }
        return Some(packet)
      }
    }
  }
  None
}
