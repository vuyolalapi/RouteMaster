class Feedback{
  String id;
  String commuterId;
  String comment;
  int rating;

  Feedback({required this.id, required this.commuterId, required this.comment, required this.rating});

  Map<String, dynamic> toMap(){
    return{
      'id': id, 'commuterId': commuterId, 'comment': comment, 'rating': rating,
  };
}}