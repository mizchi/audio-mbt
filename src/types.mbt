///|
/// PCM audio buffer with interleaved sample data.
pub(all) struct AudioBuffer {
  channels : Int
  sample_rate : Int
  data : FixedArray[Float]
} derive(Eq, Show)

///|
/// Voice playback state.
pub(all) enum VoiceState {
  Playing
  Paused
  Stopped
} derive(Eq, Show)

///|
/// A single voice playing an AudioBuffer.
pub(all) struct Voice {
  source : AudioBuffer
  mut position : Int
  mut gain : Float
  mut pan : Float
  mut state : VoiceState
  looping : Bool
} derive(Show)

///|
/// Multi-voice mixer with master gain.
pub(all) struct Mixer {
  mut voices : Array[Voice]
  mut master_gain : Float
  channels : Int
  sample_rate : Int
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
