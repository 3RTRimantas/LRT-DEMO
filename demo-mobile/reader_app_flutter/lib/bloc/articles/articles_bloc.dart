import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/firestore_service.dart';
import '../../services/gemius_analytics.dart';
import '../../services/no_sql_store.dart';
import '../../services/rest_api_client.dart';
import 'articles_event.dart';
import 'articles_state.dart';

/// BLOC priemonių pavyzdys: įvykiai -> būsenos, duomenys iš REST API,
/// talpinami lokaliame NoSQL (Hive) ir Cloud Firestore (NoSQL).
class ArticlesBloc extends Bloc<ArticlesEvent, ArticlesState> {
  ArticlesBloc({
    required RestApiClient api,
    required NoSqlStore store,
    required FirestoreService firestore,
    required GemiusAnalytics gemius,
  })  : _api = api,
        _store = store,
        _firestore = firestore,
        _gemius = gemius,
        super(const ArticlesInitial()) {
    on<LoadArticles>(_onLoad);
    on<RefreshArticles>(_onRefresh);
  }

  final RestApiClient _api;
  final NoSqlStore _store;
  final FirestoreService _firestore;
  final GemiusAnalytics _gemius;

  Future<void> _onLoad(LoadArticles event, Emitter<ArticlesState> emit) async {
    emit(const ArticlesLoading());
    await _gemius.trackPageView('home');

    final cached = await _store.loadArticles();
    if (cached.isNotEmpty) {
      emit(ArticlesLoaded(cached, fromCache: true));
    }

    try {
      final articles = await _api.fetchArticles();
      await _store.saveArticles(articles);
      emit(ArticlesLoaded(articles));
    } catch (error) {
      if (cached.isNotEmpty) {
        emit(ArticlesLoaded(cached, fromCache: true));
      } else {
        emit(ArticlesFailure(error.toString()));
      }
    }
  }

  Future<void> _onRefresh(RefreshArticles event, Emitter<ArticlesState> emit) async {
    await _onLoad(const LoadArticles(), emit);
  }
}
