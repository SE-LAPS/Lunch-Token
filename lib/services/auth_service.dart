import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  UserModel? _user;
  bool _isLoading = true;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;

  AuthService() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser != null) {
      _user = await _getUserFromFirestore(firebaseUser.uid);
    } else {
      _user = null;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<UserModel?> _getUserFromFirestore(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      print('Error getting user: $e');
    }
    return null;
  }

  Future<String?> signUp(String email, String password, String name) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (result.user != null) {
        UserModel newUser = UserModel(
          id: result.user!.uid,
          name: name,
          email: email,
          tokenBalance: 0,
          createdAt: DateTime.now(),
        );
        
        await _firestore.collection('users').doc(result.user!.uid).set(newUser.toMap());
        return null; // Success
      }
    } catch (e) {
      return e.toString();
    }
    return 'Unknown error occurred';
  }

  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // Success
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> updateTokenBalance(int newBalance) async {
    if (_user != null) {
      await _firestore.collection('users').doc(_user!.id).update({
        'tokenBalance': newBalance,
      });
      _user = _user!.copyWith(tokenBalance: newBalance);
      notifyListeners();
    }
  }
}