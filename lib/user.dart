class User {
  final int? id;
  final String name;
  final String address;
  final String imagePath; // store image path from gallery/camera

  User({this.id, required this.name, required this.address, required this.imagePath});

  // Convert User to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'imagePath': imagePath,
    };
  }

  // Convert Map to User
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      address: map['address'],
      imagePath: map['imagePath'],
    );
  }
}
