import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:offline_project/database_helper.dart';

import 'user.dart';

class UserListPage extends StatefulWidget {
  @override
  _UserListPageState createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  final DBHelper dbHelper = DBHelper();
  List<User> userList = [];

  final nameController = TextEditingController();
  final addressController = TextEditingController();
  String? selectedImagePath;

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  Future<void> loadUsers() async {
    final users = await dbHelper.getUsers();
    setState(() {
      userList = users;
    });
  }

  Future<void> pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        selectedImagePath = pickedFile.path;
      });
    }
  }

  Future<void> addUser() async {
    if (nameController.text.isEmpty || addressController.text.isEmpty || selectedImagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter all details & pick an image")),
      );
      return;
    }

    final user = User(
      name: nameController.text,
      address: addressController.text,
      imagePath: selectedImagePath!,
    );
    await dbHelper.insertUser(user);
    await loadUsers();

    // Clear input
    nameController.clear();
    addressController.clear();
    setState(() {
      selectedImagePath = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("User List")),
      body: Column(
        children: [
          TextField(controller: nameController, decoration: InputDecoration(labelText: "Name")),
          TextField(controller: addressController, decoration: InputDecoration(labelText: "Address")),

          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => pickImage(ImageSource.camera),
                icon: Icon(Icons.camera_alt),
                label: Text("Camera"),
              ),
              SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: () => pickImage(ImageSource.gallery),
                icon: Icon(Icons.photo_library),
                label: Text("Gallery"),
              ),
            ],
          ),
          if (selectedImagePath != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Image.file(File(selectedImagePath!), height: 100),
            ),

          ElevatedButton(onPressed: addUser, child: Text("Add User")),

          Expanded(
            child: ListView.builder(
              itemCount: userList.length,
              itemBuilder: (context, index) {
                final user = userList[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: FileImage(File(user.imagePath)),
                  ),
                  title: Text(user.name),
                  subtitle: Text(user.address),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await dbHelper.deleteUser(user.id!);
                      await loadUsers();
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
