class User {
  const User({required this.id, required this.name, required this.email});
  final int id;
  final String name;
  final String email;

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: _int(json['id']),
    name: '${json['name'] ?? ''}',
    email: '${json['email'] ?? ''}',
  );

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'email': email};
  factory User.fromMap(Map<String, dynamic> map) => User.fromJson(map);
  static int _int(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
}
