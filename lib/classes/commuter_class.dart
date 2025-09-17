class Commuter {
  String id;
  String username;
  String email;
  String contactNr;

  Commuter(
      {required this.id,
      required this.username,
      required this.email,
      required this.contactNr});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'contactNr': contactNr,
    };
  }

  static Commuter fromMap(Map<String, dynamic> map) {
    return Commuter(
        id: map['id'],
        username: map['username'],
        email: map['email'],
        contactNr: map['contactNr']);
  }
}
