/// Supported notice categories. Unknown wire values are rejected at the
/// data/mapper boundary — the domain only knows these cases.
enum NoticeCategory {
  classes,
  exams,
  general;

  /// Stable lowercase id used in filtering and (later) localization keys.
  String get id => name;
}
