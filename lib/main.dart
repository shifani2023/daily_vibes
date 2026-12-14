import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/auth_controller.dart';
import 'controllers/journal_controller.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/journal_service.dart';
import 'utils/constants.dart';
import 'views/auth_gate.dart';
import 'controllers/event_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Offline support: Firestore keeps a copy of your data on the phone
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );
  runApp(const DailyVibesApp());
}

class DailyVibesApp extends StatelessWidget {
  const DailyVibesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController(AuthService())),
        ChangeNotifierProvider(create: (_) => EventController()),
        ChangeNotifierProvider(
            create: (_) => JournalController(service: JournalService())),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Daily Vibes',
        theme: ThemeData(
          colorSchemeSeed: AppConstants.primary,
          useMaterial3: true,
          scaffoldBackgroundColor: AppConstants.background,
        ),
        home: const AuthGate(),
      ),
    );
  }
}
