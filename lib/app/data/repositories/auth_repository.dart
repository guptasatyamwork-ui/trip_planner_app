import 'package:get/get.dart';
import '../../core/services/firebase_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  final FirebaseService _firebase = Get.find<FirebaseService>();

  Future<UserModel> login(String email, String password) async {
    final cred = await _firebase.auth.signInWithEmailAndPassword(
        email: email, password: password);
    final doc = await _firebase.usersRef.doc(cred.user!.uid).get();
    return UserModel.fromMap(doc.data() as Map<String, dynamic>);
  }

  Future<UserModel> register(
      String name, String email, String password) async {
    final cred = await _firebase.auth.createUserWithEmailAndPassword(
        email: email, password: password);
    final user = UserModel(
      uid: cred.user!.uid,
      name: name,
      email: email,
      createdAt: DateTime.now(),
    );
    await _firebase.usersRef.doc(user.uid).set(user.toMap());
    return user;
  }

  Future<void> logout() => _firebase.auth.signOut();

  Future<void> forgotPassword(String email) =>
      _firebase.auth.sendPasswordResetEmail(email: email);

  Future<UserModel?> getCurrentUser() async {
    final uid = _firebase.uid;
    if (uid == null) return null;
    final doc = await _firebase.usersRef.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data() as Map<String, dynamic>);
  }

  bool get isLoggedIn => _firebase.currentUser != null;
}
