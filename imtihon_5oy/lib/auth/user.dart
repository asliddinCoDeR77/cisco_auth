class User {
  String id;
  String imageurl;
  String fullName;
  String email;
  String biography;
  String token;
  DateTime expiryDate;
  User(
      {required this.email,
      required this.id,
      required this.imageurl,
      required this.fullName,
      required this.expiryDate,
      required this.biography,
      required this.token});

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
        email: map['email'],
        fullName: map['fullName'],
        imageurl: map['imageurl'],
        id: map['id'],
        expiryDate: DateTime.parse(map['expiryDate']),
        biography: map['biography'],
        token: map['token']);
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'biography': biography,
      'token': token,
      'expiryDate': expiryDate.toString(),
      'imageurl': imageurl,
      'fullName': fullName,
    };
  }
}
