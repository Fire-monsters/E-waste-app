import 'dart:convert';

class EWasteUser {
  final String uid;
  final String name;
  final String email;
  final String role;

  const EWasteUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
  });

  EWasteUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? role,
  }) {
    return EWasteUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
    };
  }

  factory EWasteUser.fromMap(Map<String, dynamic> map) {
    return EWasteUser(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory EWasteUser.fromJson(String source) =>
      EWasteUser.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is EWasteUser &&
        other.uid == uid &&
        other.name == name &&
        other.email == email &&
        other.role == role;
  }

  @override
  int get hashCode =>
      uid.hashCode ^ name.hashCode ^ email.hashCode ^ role.hashCode;
}
