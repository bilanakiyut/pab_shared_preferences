import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';
import 'edit_user_form.dart';

class UserList extends StatefulWidget {
  @override
  _UserListState createState() => _UserListState();
}

class _UserListState extends State<UserList> {
  Map<String, dynamic>? user;
  // ✅ PERBAIKAN: Tambahkan :8000/api/
  final String apiUrl = "http://10.0.2.2:8000/api/users";
  int? userId;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getInt('userId');
    });

    if (userId != null) {
      fetchUser();
    }
  }

  Future<void> fetchUser() async {
    if (userId == null) return;

    print('Fetching user: $apiUrl/$userId'); // Debug log
    
    try {
      final response = await http.get(Uri.parse('$apiUrl/$userId'));

      print('Response status: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        setState(() {
          user = json.decode(response.body);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat data user')),
        );
      }
    } catch (e) {
      print('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profil'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: userId == null
          ? Center(child: Text('Please Login'))
          : user == null
              ? Center(child: CircularProgressIndicator())
              : ListView(
                  children: [
                    ListTile(
                      title: Text(user!['name']),
                      subtitle: Text(user!['email']),
                      leading: user!['foto'] != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(25),
                              child: Image.network(
                           
                                'http://10.0.2.2:8000/storage/${user!['foto']}',
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  print('Error loading image: $error');
                                  return Icon(Icons.person);
                                },
                              ),
                            )
                          : Icon(Icons.person),
                      trailing: IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditUserForm(user: user!),
                            ),
                          ).then((_) => fetchUser());
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}