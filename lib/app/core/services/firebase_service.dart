import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';

class FirebaseService extends GetxService {
  late FirebaseAuth auth;
  late FirebaseFirestore firestore;
  late FirebaseStorage storage;

  @override
  void onInit() {
    super.onInit(); // ✅ call super
    auth = FirebaseAuth.instance;
    firestore = FirebaseFirestore.instance;
    storage = FirebaseStorage.instance;
  }

  User? get currentUser => auth.currentUser;
  String? get uid => auth.currentUser?.uid;

  CollectionReference get usersRef => firestore.collection('users');
  CollectionReference get tripsRef => firestore.collection('trips');

  CollectionReference activitiesRef(String tripId) =>
      firestore.collection('trips').doc(tripId).collection('activities');

  CollectionReference expensesRef(String tripId) =>
      firestore.collection('trips').doc(tripId).collection('expenses');
}