class Ticket {
  String id;
  String commuterId;
  String scheduleId;
  double price;

  Ticket(
      {required this.id,
      required this.commuterId,
      required this.scheduleId,
      required this.price});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'commuterId': commuterId,
      'scheduleId': scheduleId,
      'price': price,
    };
  }

  static Ticket fromMap(Map<String, dynamic> map) {
    return Ticket(
        id: map['id'],
        commuterId: map['commuterId'],
        scheduleId: map['scheduleId'],
        price: map['price']);
  }
}
