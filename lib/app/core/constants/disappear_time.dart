enum DisappearTime {
  none, // 0
  days1, // 1
  days7, // 2
  days30, // 3
  year1, // 4
}

extension DisappearTimeExtension on DisappearTime {
  String get label {
    switch (this) {
      case DisappearTime.days1:
        return "1 Days";
      case DisappearTime.days7:
        return "7 Days";
      case DisappearTime.days30:
        return "30 Days";
      case DisappearTime.year1:
        return "1 Year";
      case DisappearTime.none:
      // ignore: unreachable_switch_default
      default:
        return "Off";
    }
  }
}

extension DisappearTimeMapper on DisappearTime {
  int get indexForBackend {
    return DisappearTime.values.indexOf(this); // maps to backend enum value
  }

  static DisappearTime fromBackend(int value) {
    return DisappearTime.values[value];
  }
}
