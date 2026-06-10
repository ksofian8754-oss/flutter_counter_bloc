part of 'category_bloc.dart';

sealed class CategoryEvent extends Equatable {
  const CategoryEvent();

  @override
  List<Object?> get props => [];
}

final class CategoryFetched extends CategoryEvent {}

final class CategoryDetailFetched extends CategoryEvent {
  final int id;
  const CategoryDetailFetched(this.id);

  @override
  List<Object?> get props => [id];
}

final class CategoryCreated extends CategoryEvent {
  final String name;
  final String description;
  const CategoryCreated({required this.name, required this.description});

  @override
  List<Object?> get props => [name, description];
}

final class CategoryUpdated extends CategoryEvent {
  final int id;
  final String name;
  final String description;
  const CategoryUpdated({required this.id, required this.name, required this.description});

  @override
  List<Object?> get props => [id, name, description];
}

final class CategoryDeleted extends CategoryEvent {
  final int id;
  const CategoryDeleted(this.id);

  @override
  List<Object?> get props => [id];
}
