///|
/// PCM audio buffer with interleaved sample data.
pub(all) struct AudioBuffer {
  channels : Int
  sample_rate : Int
  data : FixedArray[Float]
} derive(Eq, Show)

///|
/// Stable voice identifier.
pub(all) struct VoiceId(Int) derive(Eq, Show, Compare, Hash)

///|
/// Ring buffer for streaming audio data.
pub(all) struct RingBuffer {
  data : FixedArray[Float]
  capacity : Int
  channels : Int
  mut write_pos : Int
  mut read_pos : Int
  mut frames_available : Int
} derive(Show)

///|
/// Callback that pulls audio data into a buffer. Returns frames actually written.
pub(all) struct PullCallback((FixedArray[Float], Int) -> Int)

///|
/// Streaming audio source backed by a ring buffer.
pub(all) struct StreamingSource {
  ring : RingBuffer
  pull : PullCallback
  channels : Int
  sample_rate : Int
  mut ended : Bool
  mut total_pulled : Int
}

///|
pub impl Show for PullCallback with output(self, logger) {
  ignore(self)
  logger.write_string("<PullCallback>")
}

///|
pub impl Show for StreamingSource with output(self, logger) {
  logger.write_string(
    "StreamingSource { channels: \{self.channels}, sample_rate: \{self.sample_rate}, ended: \{self.ended} }",
  )
}

///|
/// Audio source: either a complete buffer or a streaming source.
pub(all) enum AudioSource {
  Buffer(AudioBuffer)
  Stream(StreamingSource)
} derive(Show)

///|
/// Voice playback state.
pub(all) enum VoiceState {
  Playing
  Paused
  Stopped
} derive(Eq, Show)

///|
/// A single voice playing an audio source.
pub(all) struct Voice {
  id : VoiceId
  source : AudioSource
  mut position : Float
  mut gain : Float
  mut pan : Float
  mut state : VoiceState
  looping : Bool
  sample_rate : Int
} derive(Show)

///|
/// Resampling quality presets.
pub(all) enum ResampleQuality {
  Nearest
  Linear
  Cubic
} derive(Eq, Show)

///|
/// Multi-voice mixer with master gain.
pub(all) struct Mixer {
  mut voices : Array[Voice]
  mut master_gain : Float
  channels : Int
  sample_rate : Int
  resample_quality : ResampleQuality
  mut next_voice_id : Int
}

///|
/// Audio subsystem errors.
pub suberror AudioError {
  InvalidFormat(String)
  DecodeFailed(String)
}

///|
pub impl Show for AudioError with output(self, logger) {
  match self {
    InvalidFormat(msg) => logger.write_string("InvalidFormat(\{msg})")
    DecodeFailed(msg) => logger.write_string("DecodeFailed(\{msg})")
  }
}

///|
test "AudioError display" {
  let err : AudioError = InvalidFormat("bad header")
  inspect(err, content="InvalidFormat(bad header)")
  let err2 : AudioError = DecodeFailed("truncated")
  inspect(err2, content="DecodeFailed(truncated)")
}
