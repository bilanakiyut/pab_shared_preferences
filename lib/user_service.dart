import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'user_model.dart';

class UserService {
  static const String _baseUrl = 'http://10.0.2.2/crud-app/public/users';
 
 static Future<void> createUser(User user, File? image) async {
    String? fotoPath;
    if (image != null) {
      fotoPath = await uploadImage(image);
    }

    final response = await http.post(
      Uri.parse("$_baseUrl?action=create"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': user.name,
        'email': user.email,
        'foto': fotoPath,
      }),
    );

    print('Create Response: ${response.statusCode} - ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to create user');
    }
  }

  //upload image
  static Future<String?> uploadImage(File image) async {
    final request = http.MultipartRequest('POST', Uri.parse(_baseUrl));
    request.files.add(await http.MultipartFile.fromPath('image', image.path));

    try {
      final response = await request.send();
      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final jsonData = jsonDecode(responseData);
        return jsonData['filePath']; 
      } else {
        return null;
      }
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  // READ (GET ALL USERS)
  static Future<List<User>> getUsers() async {
    try {
      final response = await http.get(
        Uri.parse("$_baseUrl?action=read"),
      );

      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List) {
          return data.map((json) => User.fromJson(json)).toList();
        } else {
          throw FormatException('Response bukan LIST: $data');
        }
      } else {
        throw Exception('Failed to load users');
      }
    } catch (e) {
      print('Error: $e');
      throw Exception("Gagal load users: $e");
    }
  }

  // UPDATE
  static Future<void> updateUser(User user, File? image) async {
    String? fotoPath;
    if (image != null) {
      fotoPath = await uploadImage(image);
    } else {
      fotoPath = user.foto; // Keep existing foto
    }

    final response = await http.post(
      Uri.parse("$_baseUrl?action=update"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': user.id,
        'name': user.name,
        'email': user.email,
        'foto': fotoPath,
      }),
    );

    print('Update Response: ${response.statusCode} - ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to update user');
    }
  }

  // DELETE
  static Future<void> deleteUser(int id) async {
    final response = await http.post(
      Uri.parse("$_baseUrl?action=delete"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id': id}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete user');
    }
  }
}