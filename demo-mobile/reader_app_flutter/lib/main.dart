import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/articles/articles_bloc.dart';
import 'bloc/articles/articles_event.dart';
import 'screens/home_screen.dart';
import 'services/auth0_service.dart';
import 'services/firestore_service.dart';
import 'services/gemius_analytics.dart';
import 'services/no_sql_store.dart';
import 'services/rest_api_client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase integracijos inicijavimas (demo režimu gali būti be konfigūracijos)
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase priemonės veiks tik su realia konfigūracija; demo tęsiamas be jų
  }

  // Lokali NoSQL (Hive) inicijavimas
  final store = NoSqlStore();
  await store.init();

  runApp(ReaderApp(store: store));
}

class ReaderApp extends StatelessWidget {
  const ReaderApp({super.key, required this.store});

  final NoSqlStore store;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<Auth0Service>(
      create: (_) => Auth0Service(),
      child: BlocProvider<ArticlesBloc>(
        create: (context) => ArticlesBloc(
          api: RestApiClient(),
          store: store,
          firestore: FirestoreService(),
          gemius: GemiusAnalytics(),
        )..add(const LoadArticles()),
        child: MaterialApp(
          title: 'Skaitymo demo',
          theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
