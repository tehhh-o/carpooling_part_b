import 'package:carpool_rider_training/pages/register_page.dart';
import 'package:carpool_rider_training/routes.dart';
import 'package:carpool_rider_training/themes/app_theme.dart';
import 'package:carpool_rider_training/widgets/custom_form_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isPasswordHidden = true;
  bool isLoading = false;
  final formKey = GlobalKey<FormState>();
  final icController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> signInUser() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: '${icController.text.trim()}@driver.cc',
        password: passwordController.text.trim(),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login Successfully'),
          duration: Duration(seconds: 1, milliseconds: 300),
        ),
      );
      Future.delayed(Duration(seconds: 1, milliseconds: 300));
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.code)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tS = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text('Kongsi Kereta')),

      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.s16),
            child: Column(
              children: [
                SizedBox(height: AppTheme.s24),
                Text('Welcome to Kongsi Kereta', style: tS.headlineSmall),
                Text(
                  'An App that makes carpooling\neasier than before!',
                  textAlign: TextAlign.center,
                  style: tS.titleSmall,
                ),
                SizedBox(height: AppTheme.s40),
                Text('Login as Rider', style: tS.titleLarge),
                SizedBox(height: AppTheme.s24),
                SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      children: [
                        CustomFormField(
                          controller: icController,
                          field: 'IC Number',
                          icon: Icons.credit_card,
                        ),
                        TextFormField(
                          controller: passwordController,
                          obscureText: isPasswordHidden,
                          decoration: InputDecoration(
                            label: Text('Password', style: tS.titleMedium),
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            hint: Text(
                              'Enter your password',
                              style: tS.bodySmall,
                            ),
                            prefixIcon: Icon(Icons.password),
                            suffixIcon: InkWell(
                              onTap: () {
                                setState(() {
                                  isPasswordHidden = isPasswordHidden
                                      ? false
                                      : true;
                                });
                              },
                              child: isPasswordHidden
                                  ? Icon(Icons.visibility_off)
                                  : Icon(Icons.visibility),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your Password';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentGeometry.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      SlideFadeRoute(page: RegisterPage()),
                    ),
                    child: Text('Register?'),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      setState(() => isLoading = true);
                      await signInUser();
                      setState(() => isLoading = false);
                    }
                  },
                  child: Text('Submit'),
                ),
              ],
            ),
          ),
          isLoading
              ? Container(
                  color: Colors.black.withAlpha(10),
                  child: Center(child: CircularProgressIndicator()),
                )
              : SizedBox(),
        ],
      ),
    );
  }
}
