// NOTE: real implementation temporarily disabled — `record` package upstream
// has a broken version chain (record 5.2.1 vs record_platform_interface 1.5.0
// vs record_linux 0.7.2). Once the upstream fix lands, re-enable the package
// in pubspec.yaml and restore the real implementation below.

class AudioRecorderService {
  String? _currentPath;

  bool get isRecording => _currentPath != null;
  String? get currentPath => _currentPath;

  Future<bool> hasPermission() async => true;

  /// Stub — pretends to record but does nothing. Replace once the `record`
  /// package is healthy again.
  Future<String?> start() async {
    // Stub — does not actually record. Returns a sentinel path so the UI's
    // recording indicator still surfaces, signalling the intent.
    _currentPath = '(audio-stub)';
    return _currentPath;
  }

  Future<String?> stop() async {
    final p = _currentPath;
    _currentPath = null;
    return p;
  }

  Future<void> dispose() async {}
}
