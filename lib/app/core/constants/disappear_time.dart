enum DisappearTime { none, days7, days15, days30, year1 }

extension DisappearTimeExtension on DisappearTime {
  String get label {
    switch (this) {
      case DisappearTime.days7:
        return "7 Days";
      case DisappearTime.days15:
        return "15 Days";
      case DisappearTime.days30:
        return "30 Days";
      case DisappearTime.year1:
        return "1 Year";
      case DisappearTime.none:
      default:
        return "Off";
    }
  }

  Duration get duration {
    switch (this) {
      case DisappearTime.days7:
        return Duration(days: 7);
      case DisappearTime.days15:
        return Duration(days: 15);
      case DisappearTime.days30:
        return Duration(days: 30);
      case DisappearTime.year1:
        return Duration(days: 365);
      case DisappearTime.none:
      default:
        return Duration.zero;
    }
  }
}
