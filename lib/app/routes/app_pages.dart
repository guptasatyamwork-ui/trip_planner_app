import 'package:get/get.dart';
import '../modules/splash/splash_screen.dart';
import '../modules/splash/splash_binding.dart'; // ✅ import from its own file
import '../modules/auth/login/login_screen.dart';
import '../modules/auth/login/login_binding.dart';
import '../modules/auth/register/register_screen.dart';
import '../modules/auth/register/register_binding.dart';
import '../modules/home/home_screen.dart';
import '../modules/home/home_binding.dart';
import '../modules/trips/trip_list/trip_list_screen.dart';
import '../modules/trips/trip_list/trip_list_binding.dart';
import '../modules/trips/trip_detail/trip_detail_screen.dart';
import '../modules/trips/trip_detail/trip_detail_binding.dart';
import '../modules/trips/create_trip/create_trip_screen.dart';
import '../modules/trips/create_trip/create_trip_binding.dart';
import '../modules/itinerary/itinerary_screen.dart';
import '../modules/itinerary/itinerary_binding.dart';
import '../modules/expenses/expenses_screen.dart';
import '../modules/expenses/expenses_binding.dart';
import '../modules/profile/profile_screen.dart';
import '../modules/profile/profile_binding.dart';
import 'app_routes.dart';

// ❌ Remove SplashBinding class from here — it belongs in splash_binding.dart only

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(), // ✅ uses imported one
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterScreen(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.tripList,
      page: () => const TripListScreen(),
      binding: TripListBinding(),
    ),
    GetPage(
      name: AppRoutes.tripDetail,
      page: () => const TripDetailScreen(),
      binding: TripDetailBinding(),
    ),
    GetPage(
      name: AppRoutes.createTrip,
      page: () => const CreateTripScreen(),
      binding: CreateTripBinding(),
    ),
    GetPage(
      name: AppRoutes.itinerary,
      page: () => const ItineraryScreen(),
      binding: ItineraryBinding(),
    ),
    GetPage(
      name: AppRoutes.expenses,
      page: () => const ExpensesScreen(),
      binding: ExpensesBinding(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileScreen(),
      binding: ProfileBinding(),
    ),
  ];
}