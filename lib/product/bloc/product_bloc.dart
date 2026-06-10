import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_counter_bloc/product/model/product_model.dart';
import 'package:flutter_counter_bloc/product/repository/product_repository.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository productRepository;

  ProductBloc({required this.productRepository}) : super(ProductInitial()) {
    on<ProductFetched>(_onFetched);
    on<ProductCreated>(_onCreated);
    on<ProductUpdated>(_onUpdated);
    on<ProductDeleted>(_onDeleted);
  }

  Future<void> _onFetched(ProductFetched event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      emit(ProductLoaded(await productRepository.getProducts()));
    } catch (e) {
      emit(ProductFailure(e.toString()));
    }
  }

  Future<void> _refresh(Emitter<ProductState> emit) async {
    emit(ProductLoaded(await productRepository.getProducts()));
  }

  Future<void> _onCreated(ProductCreated event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      await productRepository.createProduct(idCategory: event.idCategory, name: event.name, description: event.description, available: event.available, stock: event.stock, expired: event.expired);
      emit(const ProductSuccess('Product berhasil ditambahkan'));
      await _refresh(emit);
    } catch (e) {
      emit(ProductFailure(e.toString()));
    }
  }

  Future<void> _onUpdated(ProductUpdated event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      await productRepository.updateProduct(id: event.id, idCategory: event.idCategory, name: event.name, description: event.description, available: event.available, stock: event.stock, expired: event.expired);
      emit(const ProductSuccess('Product berhasil diubah'));
      await _refresh(emit);
    } catch (e) {
      emit(ProductFailure(e.toString()));
    }
  }

  Future<void> _onDeleted(ProductDeleted event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      await productRepository.deleteProduct(event.id);
      emit(const ProductSuccess('Product berhasil dihapus'));
      await _refresh(emit);
    } catch (e) {
      emit(ProductFailure(e.toString()));
    }
  }
}
