import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseOk = true;
  try {
    await Firebase.initializeApp(); // usa android/app/google-services.json
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true, // caché offline de Firestore
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  } catch (e) {
    firebaseOk = false;
    debugPrint('Firebase no se pudo inicializar: $e');
  }

  if (!firebaseOk) {
    runApp(const _FirebaseErrorApp());
    return;
  }

  final prefs = await SharedPreferences.getInstance();
  runApp(MultiProvider(providers: buildProviders(prefs), child: const SmartTrailsApp()));
}

class _FirebaseErrorApp extends StatelessWidget {
  const _FirebaseErrorApp();
  @override
  Widget build(BuildContext context) => const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Text(
                'No se pudo inicializar Firebase.\n\nColoca el archivo google-services.json en '
                'android/app/ y configura el plugin de Google Services (ver README).',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
}
