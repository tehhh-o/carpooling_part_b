import 'package:carpool_rider_training/pages/register_document.dart';
import 'package:carpool_rider_training/routes.dart';
import 'package:carpool_rider_training/themes/app_theme.dart';
import 'package:carpool_rider_training/widgets/custom_form_field.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  bool isLoading = false;
  bool isPasswordHidden = true;
  final formKey = GlobalKey<FormState>();
  final nameC = TextEditingController();
  final icC = TextEditingController();
  String selectedGender = 'Male';
  final phoneC = TextEditingController();
  final emailC = TextEditingController();
  final adderssC = TextEditingController();
  final passwordC = TextEditingController();
  final confirmPasswordC = TextEditingController();

  Future<void> createUser() async {
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: '${icC.text.trim()}@driver.cc',
        password: passwordC.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.code)));
    }
  }

  Future<void> uploadUserInfo() async {
    try {
      await FirebaseFirestore.instance
          .collection('driver')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .set({
            'name': nameC.text.trim(),
            'icNumber': icC.text.trim(),
            'gender': selectedGender,
            'phone': phoneC.text.trim(),
            'email': emailC.text.trim(),
            'address': adderssC.text.trim(),
          });
    } on FirebaseException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.code)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tS = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Hero(
          tag: 'register_appbar',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Register as Rider', style: tS.titleLarge),
              Text('Step 1 of 2', style: tS.labelLarge),
            ],
          ),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(20),
          child: Padding(
            padding: EdgeInsetsGeometry.symmetric(
              vertical: AppTheme.s16,
              horizontal: AppTheme.s24,
            ),
            child: Hero(
              tag: 'progress_bar',
              child: LinearProgressIndicator(
                value: 0.5,
                minHeight: AppTheme.s8,
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsetsGeometry.all(AppTheme.s16),
            child: Column(
              children: [
                Text('Welcome to Kongsi Kereta', style: tS.headlineSmall),
                Text(
                  'An app that makes carpooling\neasier than before!',
                  textAlign: TextAlign.center,
                  style: tS.titleSmall,
                ),
                SizedBox(height: AppTheme.s40),
                Text("Register (Personal Information)", style: tS.titleLarge),
                SizedBox(height: AppTheme.s24),
                Expanded(
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        children: [
                          CustomFormField(
                            controller: nameC,
                            icon: Icons.person,
                            field: 'Name',
                          ),
                          CustomFormField(
                            controller: icC,
                            icon: Icons.credit_card,
                            field: 'IC',
                          ),
                          DropdownButtonFormField(
                            decoration: InputDecoration(
                              label: Text('Gender', style: tS.titleMedium),
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              hintText: 'Gender',
                              prefixIcon: Icon(Icons.wc),
                            ),
                            items: ['Male', 'Female'].map((String item) {
                              return DropdownMenuItem<String>(
                                value: item,
                                child: Text(item),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedGender = value!;
                              });
                            },
                          ),
                          SizedBox(height: AppTheme.s16),
                          CustomFormField(
                            controller: phoneC,
                            icon: Icons.phone,
                            field: "Phone",
                          ),
                          CustomFormField(
                            controller: emailC,
                            icon: Icons.mail,
                            field: "Email",
                          ),
                          CustomFormField(
                            controller: adderssC,
                            icon: Icons.home,
                            field: 'Address',
                          ),
                          TextFormField(
                            controller: passwordC,
                            obscureText: isPasswordHidden,
                            decoration: InputDecoration(
                              label: Text('Password', style: tS.titleMedium),
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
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
                          SizedBox(height: AppTheme.s16),
                          TextFormField(
                            controller: confirmPasswordC,
                            obscureText: isPasswordHidden,
                            decoration: InputDecoration(
                              label: Text(
                                'Confirm Password',
                                style: tS.titleMedium,
                              ),
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              hint: Text(
                                'Enter your password again',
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
                ),

                Hero(
                  tag: 'register_submit_button',
                  child: ElevatedButton(
                    onPressed: () async {
                      if (formKey.currentState!.validate()) {
                        setState(() => isLoading = true);
                        await createUser();
                        await uploadUserInfo();
                        setState(() => isLoading = false);

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Information Submitted Sucessfully',
                              ),
                            ),
                          );
                          Navigator.push(
                            context,
                            SlideFadeRoute(page: RegisterDocument()),
                          );
                        }
                      }
                    },
                    child: Text('Submit'),
                  ),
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

/*
Students create profiles with information about personality traits (name, IC,
gender, phone, email, address, photo). The profile page should prompt the
user for a password.
■ Upload IC (depan belakang)
■ QR
*/
