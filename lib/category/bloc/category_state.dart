part of 'category_bloc.dart';

sealed class CategoryState extends Equatable {
  const CategoryState();

  @override
  List<Object?> get props => [];
}

final class CategoryInitial extends CategoryState {}
final class CategoryLoading extends CategoryState {}

final class CategoryLoaded extends CategoryState {
  final List<CategoryModel> categories;
  const CategoryLoaded(this.categories);

  @override
  List<Object?> get props => [categories];
}

final class CategoryDetailLoaded extends CategoryState {
  final CategoryModel category;
  const CategoryDetailLoaded(this.category);

  @override
  List<Object?> get props => [category];
}

final class CategorySuccess extends CategoryState {
  final String message;
  const CategorySuccess(this.message);

  @override
  List<Object?> get props => [message];
}

final class CategoryFailure extends CategoryState {
  final String error;
  const CategoryFailure(this.error);

  @override
  List<Object?> get props => [error];
}
