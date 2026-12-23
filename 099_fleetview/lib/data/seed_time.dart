/// Sample records are dated around the moment the app first starts.
DateTime ago({int days = 0, int hours = 0, int minutes = 0}) => DateTime.now()
    .subtract(Duration(days: days, hours: hours, minutes: minutes));

DateTime ahead({int days = 0, int hours = 0}) =>
    DateTime.now().add(Duration(days: days, hours: hours));
