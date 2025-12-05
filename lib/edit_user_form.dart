import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;

class EditUserForm extends StatefulWidget {
  final Map<String, dynamic> user;

  EditUserForm({required this.user});

  @override
  _EditUserFormState createState() => _EditUserFormState();
}

class _EditUserFormState extends State<EditUserForm> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  File? _image;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    _namaController.text = widget.user['name'];
    _emailController.text = widget.user['email'];
    _passwordController.text = '';
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final uri = Uri.parse(
          'http://10.0.2.2:8000/api/users/${widget.user['id']}');
          
      var request = http.MultipartRequest('POST', uri)
        ..fields['name'] = _namaController.text
        ..fields['email'] = _emailController.text
        ..fields['password'] = _passwordController.text;

      if (_image != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'foto',
            _image!.path,
          ),
        );
      }

      final response = await request.send();

      if (response.statusCode == 200 || response.statusCode == 201) {
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update user')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text('Edit User'),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _namaController,
                  decoration: InputDecoration(labelText: 'Name'),
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter a name' : null,
                ),
                SizedBox(height: 10),

                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(labelText: 'Email'),
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter an email' : null,
                ),
                SizedBox(height: 10),

                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter a password' : null,
                ),
                SizedBox(height: 20),

                // FOTO USER
                widget.user['foto'] != null
                    ? Image.network(
                        'http://10.10.126.37/crud-app/public/storage/${widget.user['foto']}',
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      )
                    : Text('No image available'),

                SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _pickImage,
                  child: Text('Pick Image'),
                ),

                SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _submitForm,
                  child: Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
