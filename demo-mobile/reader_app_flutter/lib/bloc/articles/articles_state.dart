import 'package:equatable/equatable.dart';

import '../../models/article.dart';

abstract class ArticlesState extends Equatable {
  const ArticlesState();

  @override
  List<Object?> get props => [];
}

class ArticlesInitial extends ArticlesState {
  const ArticlesInitial();
}

class ArticlesLoading extends ArticlesState {
  const ArticlesLoading();
}

class ArticlesLoaded extends ArticlesState {
  const ArticlesLoaded(this.articles, {this.fromCache = false});

  final List<Article> articles;
  final bool fromCache;

  @override
  List<Object?> get props => [articles, fromCache];
}

class ArticlesFailure extends ArticlesState {
  const ArticlesFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
