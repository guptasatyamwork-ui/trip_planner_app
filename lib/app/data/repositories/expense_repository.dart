import 'package:get/get.dart';
import '../../core/services/firebase_service.dart';
import '../models/expense_model.dart';

class ExpenseRepository {
  final FirebaseService _firebase = Get.find<FirebaseService>();

  Future<List<ExpenseModel>> getAllExpenses() async {
    final uid = _firebase.uid;
    if (uid == null) return [];
    final trips = await _firebase.tripsRef
        .where('userId', isEqualTo: uid)
        .get();

    final List<ExpenseModel> all = [];
    for (final trip in trips.docs) {
      final snap = await _firebase.expensesRef(trip.id).get();
      all.addAll(snap.docs.map(
          (d) => ExpenseModel.fromMap(d.id, d.data() as Map<String, dynamic>)));
    }
    return all;
  }
}
