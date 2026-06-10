part of 'product_bloc.dart';

sealed class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

final class ProductFetched extends ProductEvent {}

final class ProductCreated extends ProductEvent {
  final int idCategory;
  final String name;
  final String description;
  final bool available;
  final int stock;
  final String expired;
  const ProductCreated({required this.idCategory, required this.name, required this.description, required this.available, required this.stock, required this.expired});

  @override
  List<Object?> get props => [idCategory, name, description, available, stock, expired];
}

final class ProductUpdated extends ProductEvent {
  final int id;
  final int idCategory;
  final String name;
  final String description;
  final bool available;
  final int stock;
  final String expired;
  const ProductUpdated({required this.id, required this.idCategory, required this.name, required this.description, required this.available, required this.stock, required this.expired});

  @override
  List<Object?> get props => [id, idCategory, name, description, available, stock, expired];
}

final class ProductDeleted extends ProductEvent {
  final int id;
  const ProductDeleted(this.id);

  @override
  List<Object?> get props => [id];
}
