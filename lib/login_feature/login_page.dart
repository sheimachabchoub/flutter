import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const new({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Form(
            child: Column(
              children: [
                const FlutterLogo(),
                //Image.asset('assets/images/image.png'),
                CustomInput(
                  prefixIcon: Icons.email,
                  label: 'email',
                  hint: 'yourexample@email',
                  validator: (value) {
                    if (value == null) {
                      return 'Email is required';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    var email = value;
                  },
                ),
                const SizedBox(height: 16),
                CustomInput(
                  prefixIcon: Icons.lock,
                  label: 'password',
                  hint: '************',
                  isPassword: true,
                  validator: (String? p1) {},
                  onSaved: (String? p1) {},
                ),
                TextButton(child: Text('Login',), onPressed : (){}),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CustomInput extends StatelessWidget {
  final String label;
  final String hint;
  final IconData prefixIcon;
  final bool isPassword;
  final String? Function(String?) validator;
  final void Function(String?) onSaved;
  const new({
    super.key,
    required this.hint,
    required this.label,
    required this.prefixIcon,
    required this.validator,
    required this.onSaved,
    this.isPassword = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      validator: validator,
      onSaved: onSaved,
      obscureText: isPassword,
      decoration: InputDecoration(
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.red),
        ),
        labelText: label,
        labelStyle: TextStyle(fontWeight: FontWeight.bold),
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey),
        prefixIcon: Icon(prefixIcon),
        suffixIcon: isPassword
            ? IconButton(icon: Icon(Icons.visibility), onPressed: () {})
            : null,
      ),
    );
  }
}
