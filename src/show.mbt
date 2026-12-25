// Keep the compact Show format used by callers of the audio API.
// In particular, a streaming source only prints its summary, never its ring buffer.

///|
pub impl Show for VoiceId with fn to_string(self) {
  repr(self)
}

///|
pub impl Show for VoiceState with fn to_string(self) {
  repr(self)
}

///|
pub impl Show for ResampleQuality with fn to_string(self) {
  repr(self)
}

///|
pub impl Show for EnvelopePhase with fn to_string(self) {
  repr(self)
}

///|
pub impl Show for CachePolicy with fn to_string(self) {
  repr(self)
}

///|
pub impl Show for AudioBuffer with fn output(self, logger) {
  logger <+
    "{channels: \{self.channels}, sample_rate: \{self.sample_rate}, data: "
  logger.write_iter(self.data.iter())
  logger <+ "}"
}

///|
pub impl Show for RingBuffer with fn output(self, logger) {
  logger <+ "{data: "
  logger.write_iter(self.data.iter())
  logger <+ ", capacity: \{self.capacity}, channels: \{self.channels}"
  logger <+ ", write_pos: \{self.write_pos}, read_pos: \{self.read_pos}"
  logger <+ ", frames_available: \{self.frames_available}}"
}

///|
pub impl Show for AudioSource with fn output(self, logger) {
  match self {
    Buffer(buf) => logger <+ "Buffer(\{buf})"
    Stream(stream) => logger <+ "Stream(\{stream})"
  }
}

///|
pub impl Show for AudioCommand with fn output(self, logger) {
  match self {
    PlaySource(source, gain, pan, looping) =>
      logger <+ "PlaySource(\{source}, \{gain}, \{pan}, \{looping})"
    _ => logger.write_string(repr(self))
  }
}

///|
fn[T : Show] write_option(logger : &Logger, value : T?) -> Unit {
  match value {
    Some(x) => logger <+ "Some(\{x})"
    None => logger <+ "None"
  }
}

///|
pub impl Show for Voice with fn output(self, logger) {
  logger <+
    "{id: \{self.id}, source: \{self.source}, position: \{self.position}"
  logger <+ ", gain: \{self.gain}, pan: \{self.pan}, state: \{self.state}"
  logger <+ ", looping: \{self.looping}, sample_rate: \{self.sample_rate}"
  logger <+
    ", loop_start: \{self.loop_start}, loop_end: \{self.loop_end}, envelope: "
  write_option(logger, self.envelope)
  logger <+ ", effects: "
  logger.write_iter(self.effects.iter())
  logger <+ "}"
}

///|
pub impl Show for EnvelopeConfig with fn output(self, logger) {
  logger <+ "{attack: \{self.attack}, decay: \{self.decay}"
  logger <+ ", sustain: \{self.sustain}, release_time: \{self.release_time}}"
}

///|
pub impl Show for Envelope with fn output(self, logger) {
  logger <+ "{config: \{self.config}, sample_rate: \{self.sample_rate}"
  logger <+ ", phase: \{self.phase}, level: \{self.level}"
  logger <+ ", phase_position: \{self.phase_position}"
  logger <+ ", release_start_level: \{self.release_start_level}}"
}

///|
pub impl Show for BiquadState with fn output(self, logger) {
  logger <+ "{b0: \{self.b0}, b1: \{self.b1}, b2: \{self.b2}"
  logger <+
    ", a1: \{self.a1}, a2: \{self.a2}, z1: \{self.z1}, z2: \{self.z2}, right: "
  write_option(logger, self.right)
  logger <+ "}"
}

///|
pub impl Show for DelayState with fn output(self, logger) {
  logger <+ "{buffer: "
  logger.write_iter(self.buffer.iter())
  logger <+
    ", write_pos: \{self.write_pos}, delay_samples: \{self.delay_samples}"
  logger <+ ", feedback: \{self.feedback}, mix: \{self.mix}, right: "
  write_option(logger, self.right)
  logger <+ "}"
}

///|
pub impl Show for EffectNode with fn output(self, logger) {
  match self {
    Lowpass(state) => logger <+ "Lowpass(\{state})"
    Highpass(state) => logger <+ "Highpass(\{state})"
    Delay(state) => logger <+ "Delay(\{state})"
  }
}

///|
pub impl Show for CacheEntry with fn output(self, logger) {
  logger <+ "{buffer: \{self.buffer}, policy: \{self.policy}"
  logger <+ ", byte_size: \{self.byte_size}, last_access: \{self.last_access}}"
}

///|
pub impl Show for AssetCache with fn output(self, logger) {
  logger <+ "{entries: {"
  let mut first = true
  for key, entry in self.entries {
    if !first {
      logger <+ ", "
    }
    logger <+ "\{key}: \{entry}"
    first = false
  }
  logger <+ "}, total_bytes: \{self.total_bytes}, max_bytes: \{self.max_bytes}"
  logger <+
    ", max_entries: \{self.max_entries}, access_counter: \{self.access_counter}}"
}

///|
pub impl Show for BitReader with fn to_string(self) {
  repr(self)
}

///|
pub impl Show for OggPage with fn to_string(self) {
  repr(self)
}

///|
pub impl Show for OggDemuxer with fn to_string(self) {
  repr(self)
}

///|
pub impl Show for VorbisCodebook with fn to_string(self) {
  repr(self)
}

///|
pub impl Show for VorbisInfo with fn to_string(self) {
  repr(self)
}

///|
pub impl Show for VorbisFloorConfig with fn to_string(self) {
  repr(self)
}

///|
pub impl Show for VorbisResidueConfig with fn to_string(self) {
  repr(self)
}

///|
pub impl Show for VorbisMapping with fn to_string(self) {
  repr(self)
}

///|
pub impl Show for VorbisMode with fn to_string(self) {
  repr(self)
}
