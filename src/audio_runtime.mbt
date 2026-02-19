///|
/// High-level audio runtime that integrates the mixer with backend hooks.
pub(all) struct AudioRuntime {
  mixer : Mixer
  output_buffer : FixedArray[Float]
  frames_per_tick : Int
  mut tick_count : Int
  mut initialized : Bool
}

///|
/// Create a new audio runtime.
/// sample_rate: output sample rate (e.g. 44100)
/// tps: ticks per second (e.g. 60 for 60fps game loop)
pub fn new_audio_runtime(sample_rate : Int, tps : Int) -> AudioRuntime {
  let frames_per_tick = sample_rate / tps
  let buffer_size = frames_per_tick * 2 // stereo
  AudioRuntime::{
    mixer: new_mixer(sample_rate),
    output_buffer: FixedArray::make(buffer_size, 0.0),
    frames_per_tick,
    tick_count: 0,
    initialized: false,
  }
}

///|
/// Run one game tick: mix audio and write to backend.
pub fn audio_tick(rt : AudioRuntime) -> Unit {
  if not(rt.initialized) {
    let hooks = get_audio_backend_hooks()
    (hooks.initialize)(rt.mixer.sample_rate, rt.mixer.channels)
    rt.initialized = true
  }
  tick(rt.mixer, rt.frames_per_tick, rt.output_buffer)
  let hooks = get_audio_backend_hooks()
  (hooks.write)(rt.output_buffer, rt.frames_per_tick)
  rt.tick_count = rt.tick_count + 1
  collect_stopped(rt.mixer)
}

///|
/// Play a sound buffer through the runtime. Returns voice index.
pub fn play_sound(
  rt : AudioRuntime,
  buffer : AudioBuffer,
  gain? : Float = 1.0,
  pan? : Float = 0.0,
  looping? : Bool = false,
) -> Int {
  let voice = new_voice(buffer, gain~, pan~, looping~)
  add_voice(rt.mixer, voice)
}
