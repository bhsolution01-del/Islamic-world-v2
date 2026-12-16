/// Primary navigation areas of Islamic World.
///
/// The order of the values maps directly to the order of the destinations in the
/// bottom navigation bar.
enum AppTab {
  home,
  quran,
  prayer,
  qibla,
  tasbih;

  /// The tab at [index], clamped to the valid range.
  static AppTab fromIndex(int index) {
    if (index < 0 || index >= AppTab.values.length) {
      return AppTab.home;
    }
    return AppTab.values[index];
  }
}
