class Schedule {
  String scheduleID;
  String fromArea;
  String toArea;
  String day;
  List<String> times;
  double price;

  Schedule({
    required this.scheduleID,
    required this.fromArea,
    required this.toArea,
    required this.day,
    required this.times,
    required this.price,
  });

  factory Schedule.fromMap(Map<String, dynamic> map, String documentID) {
    List<String> timeList = List<String>.from(map['Times'] ?? []);

    return Schedule(
      scheduleID: documentID,
      fromArea: map['FromArea'] as String,
      toArea: map['ToArea'] as String,
      day: map['Day'] as String,
      times: timeList,
      price: (map['Price'] ?? 0).toDouble(),
    );
  }
}


