/// Deterministic one-shot failure / empty-response controls for the mock
/// transport. Independent of UI; the Riverpod debug-flags provider (Phase 09)
/// will own an instance of this class.
class MockDebugControls {
  /// When true, the next GET request fails once (HTTP 500), then auto-resets.
  bool failNextLoad = false;

  /// When true, the next POST request fails once (HTTP 500), then auto-resets.
  bool failNextSave = false;

  /// When true, GET responses return an empty notice list until toggled off.
  bool emptyResponse = false;
}
