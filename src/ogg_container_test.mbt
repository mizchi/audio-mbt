///|
/// Build a minimal OGG page with given segments.
fn build_ogg_page(
  header_type : Int,
  serial : Int,
  page_seq : Int,
  segment_data : Array[Array[Byte]],
) -> Array[Byte] {
  let result : Array[Byte] = []
  // Sync pattern "OggS"
  result.push(b'\x4F')
  result.push(b'\x67')
  result.push(b'\x67')
  result.push(b'\x53')
  // Version
  result.push(b'\x00')
  // Header type
  result.push(header_type.to_byte())
  // Granule position (8 bytes, all zeros)
  for _ in 0..<8 {
    result.push(b'\x00')
  }
  // Serial number (4 bytes LE)
  result.push((serial & 0xFF).to_byte())
  result.push(((serial >> 8) & 0xFF).to_byte())
  result.push(((serial >> 16) & 0xFF).to_byte())
  result.push(((serial >> 24) & 0xFF).to_byte())
  // Page sequence (4 bytes LE)
  result.push((page_seq & 0xFF).to_byte())
  result.push(((page_seq >> 8) & 0xFF).to_byte())
  result.push(((page_seq >> 16) & 0xFF).to_byte())
  result.push(((page_seq >> 24) & 0xFF).to_byte())
  // CRC (4 bytes, zeros - we skip CRC validation)
  for _ in 0..<4 {
    result.push(b'\x00')
  }
  // Number of segments
  let num_segments = segment_data.length()
  result.push(num_segments.to_byte())
  // Segment table
  for seg in segment_data {
    result.push(seg.length().to_byte())
  }
  // Segment data
  for seg in segment_data {
    for b in seg {
      result.push(b)
    }
  }
  result
}

///|
test "ogg demuxer single page single packet" {
  let seg_data : Array[Byte] = [b'\x01', b'\x02', b'\x03']
  let page = build_ogg_page(0x02, 1, 0, [seg_data]) // BOS flag
  let bytes = Bytes::from_array(page)
  let demuxer = @audio.new_ogg_demuxer(bytes)
  let packet = @audio.next_packet(demuxer)
  match packet {
    Some(p) => {
      assert_eq(p.length(), 3)
      assert_eq(p[0].to_int(), 1)
      assert_eq(p[1].to_int(), 2)
      assert_eq(p[2].to_int(), 3)
    }
    None => assert_true(false)
  }
}

///|
test "ogg demuxer multiple packets in one page" {
  let seg1 : Array[Byte] = [b'\xAA', b'\xBB']
  let seg2 : Array[Byte] = [b'\xCC']
  let page = build_ogg_page(0x02, 1, 0, [seg1, seg2])
  let bytes = Bytes::from_array(page)
  let demuxer = @audio.new_ogg_demuxer(bytes)
  let p1 = @audio.next_packet(demuxer)
  match p1 {
    Some(p) => assert_eq(p.length(), 2)
    None => assert_true(false)
  }
  let p2 = @audio.next_packet(demuxer)
  match p2 {
    Some(p) => {
      assert_eq(p.length(), 1)
      assert_eq(p[0].to_int(), 0xCC)
    }
    None => assert_true(false)
  }
}

///|
test "ogg demuxer returns None when exhausted" {
  let seg : Array[Byte] = [b'\x01']
  let page = build_ogg_page(0x02, 1, 0, [seg])
  let bytes = Bytes::from_array(page)
  let demuxer = @audio.new_ogg_demuxer(bytes)
  @audio.next_packet(demuxer) |> ignore
  let p = @audio.next_packet(demuxer)
  assert_true(p is None)
}

///|
test "ogg demuxer error on invalid sync" {
  let bytes = Bytes::from_array([b'\x00', b'\x00', b'\x00', b'\x00'])
  let demuxer = @audio.new_ogg_demuxer(bytes)
  let mut caught = false
  try @audio.next_packet(demuxer) |> ignore catch {
    @audio.AudioError::DecodeFailed(_) => caught = true
    _ => ()
  }
  assert_true(caught)
}
