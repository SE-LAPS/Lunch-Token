import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

class FirebaseTest extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Firebase.initializeApp(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return Text('Firebase Connected! ✅');
        }
        if (snapshot.hasError) {
          return Text('Firebase Error: ${snapshot.error}');
        }
        return CircularProgressIndicator();
      },
    );
  }
}