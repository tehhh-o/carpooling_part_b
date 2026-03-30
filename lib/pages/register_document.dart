import 'dart:io';

import 'package:carpool_rider_training/themes/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class RegisterDocument extends StatefulWidget {
  const RegisterDocument({super.key});

  @override
  State<RegisterDocument> createState() => _RegisterDocumentState();
}

class _RegisterDocumentState extends State<RegisterDocument> {
  bool isLoading = false;
  File? frontDoc;
  File? backDoc;
  File? profilePic;

  Future<File?> pickImage(ImageSource imageSource) async {
    final returnedImage = await ImagePicker().pickImage(
      source: imageSource,
      imageQuality: 75,
      maxWidth: 270,
    );
    if (returnedImage == null) return null;
    return File(returnedImage.path);
  }

  Future<void> uploadDocuemnt() async {
    try {
      final userUid = FirebaseAuth.instance.currentUser!.uid;
      final imageRef = FirebaseStorage.instance.ref('docs').child(userUid);

      final frontRef = await imageRef
          .child('front_$userUid')
          .putFile(frontDoc!);
      final backRef = await imageRef.child('back_$userUid').putFile(backDoc!);
      final profilePicRef = await imageRef
          .child('profile_pic_$userUid')
          .putFile(profilePic!);

      final frontUrl = await frontRef.ref.getDownloadURL();
      final backUrl = await backRef.ref.getDownloadURL();
      final profilePicUrl = await profilePicRef.ref.getDownloadURL();

      await FirebaseFirestore.instance.collection('driver').doc(userUid).update(
        {
          'document': {'frontUrl': frontUrl, 'backUrl': backUrl},
          'profilePicUrl': profilePicUrl,
        },
      );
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
              Text('Register as Rider', style: tS.titleMedium),
              Text('Step 2 of 2', style: tS.labelLarge),
            ],
          ),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(20),
          child: Hero(
            tag: 'progress_bar',
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: AppTheme.s16,
                horizontal: AppTheme.s24,
              ),
              child: LinearProgressIndicator(value: 1),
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
                Text('Upload Documents (3 Document)', style: tS.titleLarge),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(height: AppTheme.s16),
                        frontDoc == null
                            ? Container(
                                color: Colors.grey[300],
                                width: 270,
                                height: 130,
                              )
                            : Image.file(frontDoc!, height: 130),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppTheme.s8,
                          ),
                          child: Text('Front IC', style: tS.bodySmall),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  final img = await pickImage(
                                    ImageSource.camera,
                                  );
                                  setState(() {
                                    frontDoc = img;
                                  });
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(Icons.camera_alt),
                                    Text(
                                      'Pick from Camera',
                                      style: tS.labelLarge,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: AppTheme.s12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  final img = await pickImage(
                                    ImageSource.gallery,
                                  );
                                  setState(() {
                                    frontDoc = img;
                                  });
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(Icons.photo),
                                    Text(
                                      'Pick from Gallery',
                                      style: tS.labelLarge,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: AppTheme.s24),

                        backDoc == null
                            ? Container(
                                color: Colors.grey[300],
                                width: 270,
                                height: 130,
                              )
                            : Image.file(backDoc!, height: 130),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppTheme.s8,
                          ),
                          child: Text('Back IC', style: tS.bodySmall),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  final img = await pickImage(
                                    ImageSource.camera,
                                  );
                                  setState(() {
                                    backDoc = img;
                                  });
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(Icons.camera_alt),
                                    Text(
                                      'Pick from Camera',
                                      style: tS.labelLarge,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: AppTheme.s12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  final img = await pickImage(
                                    ImageSource.gallery,
                                  );
                                  setState(() {
                                    backDoc = img;
                                  });
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(Icons.photo),
                                    Text(
                                      'Pick from Gallery',
                                      style: tS.labelLarge,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: AppTheme.s24),

                        profilePic == null
                            ? Container(
                                color: Colors.grey[300],
                                width: 270,
                                height: 130,
                              )
                            : Image.file(profilePic!, height: 130),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppTheme.s8,
                          ),
                          child: Text('Profile Picture', style: tS.bodySmall),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  await pickImage(ImageSource.camera).then(
                                    (img) => setState(() => profilePic = img),
                                  );
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(Icons.camera_alt),
                                    Text(
                                      'Pick from Camera',
                                      style: tS.labelLarge,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: AppTheme.s12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  await pickImage(ImageSource.gallery).then(
                                    (img) => setState(() => profilePic = img),
                                  );
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(Icons.photo),
                                    Text(
                                      'Pick from Gallery',
                                      style: tS.labelLarge,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                Hero(
                  tag: 'register_submit_button',
                  child: ElevatedButton(
                    onPressed: () async {
                      if (frontDoc == null ||
                          backDoc == null ||
                          profilePic == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Please Upload all Images')),
                        );
                      } else {
                        setState(() => isLoading = true);
                        await uploadDocuemnt();
                        setState(() => isLoading = false);

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'All Document Uploaded. Proceed to Login',
                              ),
                              duration: const Duration(
                                seconds: 1,
                                milliseconds: 350,
                              ),
                            ),
                          );
                          await FirebaseAuth.instance.signOut();
                          Future.delayed(
                            Duration(seconds: 1, milliseconds: 300),
                            () => Navigator.popUntil(
                              context,
                              (route) => route.isFirst,
                            ),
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
