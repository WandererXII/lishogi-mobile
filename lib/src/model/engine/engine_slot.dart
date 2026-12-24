/// Where an engine runs. At most one engine per slot can be live.
///
/// This is the only place in the app that names the native single-instance constraint;
/// everything above works with [EngineSpec] and never has to think about it. Two [EngineSpec]s
/// that resolve to the same native slot are the same spec, so a native slot can never be asked for
/// two engines through the ordinary engine plumbing.
enum EngineSlot() {
  /// Fairy-Stockfish, in the process of the app.
  fairy,

  /// YaneuraOu, in a process of its own. One is enough, for the memory it takes.
  yaneuraOu,
}
