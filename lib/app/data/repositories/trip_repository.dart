import 'package:get/get.dart';
import '../../core/services/firebase_service.dart';
import '../models/trip_model.dart';
import '../models/activity_model.dart';
import '../models/expense_model.dart';

class TripRepository {
  final FirebaseService _firebase = Get.find<FirebaseService>();

  Future<List<TripModel>> getTrips() async {
    final uid = _firebase.uid;
    if (uid == null) return [];
    final snap = await _firebase.tripsRef
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs
        .map((d) => TripModel.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList();
  }

  Future<TripModel> createTrip(TripModel trip) async {
    final ref = await _firebase.tripsRef.add(trip.toMap());
    return TripModel.fromMap(ref.id, trip.toMap());
  }

  Future<void> updateTrip(TripModel trip) =>
      _firebase.tripsRef.doc(trip.id).update(trip.toMap());

  Future<void> deleteTrip(String tripId) =>
      _firebase.tripsRef.doc(tripId).delete();

  // Activities
  Future<List<ActivityModel>> getActivities(String tripId) async {
    final snap = await _firebase.activitiesRef(tripId)
        .orderBy('date')
        .get();
    return snap.docs
        .map((d) =>
            ActivityModel.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList();
  }

  Future<void> addActivity(String tripId, ActivityModel activity) =>
      _firebase.activitiesRef(tripId).add(activity.toMap());

  Future<void> deleteActivity(String tripId, String activityId) =>
      _firebase.activitiesRef(tripId).doc(activityId).delete();

  // Expenses
  Future<List<ExpenseModel>> getExpenses(String tripId) async {
    final snap = await _firebase.expensesRef(tripId)
        .orderBy('date', descending: true)
        .get();
    return snap.docs
        .map((d) =>
            ExpenseModel.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList();
  }

  Future<void> addExpense(String tripId, ExpenseModel expense) =>
      _firebase.expensesRef(tripId).add(expense.toMap());

  Future<void> deleteExpense(String tripId, String expenseId) =>
      _firebase.expensesRef(tripId).doc(expenseId).delete();
}
