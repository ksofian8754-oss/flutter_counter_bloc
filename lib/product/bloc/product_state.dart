part of 'product_bloc.dart';

sealed class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

final class ProductInitial extends ProductState {}
final class ProductLoading extends ProductState {}

final class ProductLoaded extends ProductState {
  final List<ProductModel> products;
  const ProductLoaded(this.products);

  @override
  List<Object?> get props => [products];
}

final class ProductSuccess extends ProductState {
  final String message;
  const ProductSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

final class ProductFailure extends ProductState {
  final String error;
  const ProductFailure(this.error);

  @override
  List<Object?> get props => [error];
}
