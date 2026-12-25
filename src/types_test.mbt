///|
test "AudioBuffer construction" {
  let buf = @audio.AudioBuffer::{
    channels: 2,
    sample_rate: 44100,
    data: FixedArray::make(4, 0.0),
  }
  inspect(buf.channels, content="2")
  inspect(buf.sample_rate, content="44100")
  inspect(buf.data.length(), content="4")
}

///|
test "VoiceState enum" {
  inspect(@audio.VoiceState::Playing, content="Playing")
  inspect(@audio.VoiceState::Paused, content="Paused")
  inspect(@audio.VoiceState::Stopped, content="Stopped")
  assert_true(@audio.VoiceState::Playing == @audio.VoiceState::Playing)
  assert_true(@audio.VoiceState::Playing != @audio.VoiceState::Stopped)
}

///|
test "AudioCommand keeps compact source display" {
  let buffer = @audio.new_audio_buffer(1, 44100, 2)
  @audio.set_sample(buffer, 1, 0, 0.5)
  inspect(
    @audio.PlaySource(@audio.Buffer(buffer), 1.0, 0.0, false),
    content=(
      #|PlaySource(Buffer({channels: 1, sample_rate: 44100, data: [0, 0.5]}), 1, 0, false)
    ),
  )
  let stream = @audio.new_streaming_source(
    @audio.PullCallback(fn(_, _) { 0 }),
    1,
    44100,
    buffer_frames=4,
  )
  inspect(
    @audio.PlaySource(@audio.Stream(stream), 1.0, 0.0, false),
    content=(
      #|PlaySource(Stream(StreamingSource { channels: 1, sample_rate: 44100, ended: false }), 1, 0, false)
    ),
  )
}
