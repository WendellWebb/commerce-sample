import 'dart:collection';

void main() {
  DateTime time = DateTime.now();
  DateTime otherTime = DateTime.fromMicrosecondsSinceEpoch(0);
  time = DateTime(time.year, time.month, time.day);
  SplayTreeMap<DateTime, List> tiger = SplayTreeMap();
  tiger[otherTime] = [];
  tiger[otherTime]!.add("Hello");
  print(tiger);
}
