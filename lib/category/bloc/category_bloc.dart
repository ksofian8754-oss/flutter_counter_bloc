import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_counter_bloc/category/model/category_model.dart';
import 'package:flutter_counter_bloc/category/repository/category_repository.dart';

part 'category_event.dart';
part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoryRepository categoryRepository;

  CategoryBloc({required this.categoryRepository}) : super(CategoryInitial()) {
    on<CategoryFetched>(_onFetched);
    on<CategoryDetailFetched>(_onDetailFetched);
    on<CategoryCreated>(_onCreated);
    on<CategoryUpdated>(_onUpdated);
    on<CategoryDeleted>(_onDeleted);
  }

  Future<void> _onFetched(CategoryFetched event, Emitter<CategoryState> emit) async {
    emit(CategoryLoading());
    try {
      final categories = await categoryRepository.getCategories();
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryFailure(e.toString()));
    }
  }

  Future<void> _onDetailFetched(CategoryDetailFetched event, Emitter<CategoryState> emit) async {
    emit(CategoryLoading());
    try {
      final category = await categoryRepository.getCategoryById(event.id);
      emit(CategoryDetailLoaded(category));
    } catch (e) {
      emit(CategoryFailure(e.toString()));
    }
  }

  Future<void> _onCreated(CategoryCreated event, Emitter<CategoryState> emit) async {
    emit(CategoryLoading());
    try {
      await categoryRepository.createCategory(name: event.name, description: event.description);
      emit(const CategorySuccess('Category berhasil ditambahkan'));
      final categories = await categoryRepository.getCategories();
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryFailure(e.toString()));
    }
  }

  Future<void> _onUpdated(CategoryUpdated event, Emitter<CategoryState> emit) async {
    emit(CategoryLoading());
    try {
      await categoryRepository.updateCategory(id: event.id, name: event.name, description: event.description);
      emit(const CategorySuccess('Category berhasil diubah'));
      final categories = await categoryRepository.getCategories();
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryFailure(e.toString()));
    }
  }

  Future<void> _onDeleted(CategoryDeleted event, Emitter<CategoryState> emit) async {
    emit(CategoryLoading());
    try {
      await categoryRepository.deleteCategory(event.id);
      emit(const CategorySuccess('Category berhasil dihapus'));
      final categories = await categoryRepository.getCategories();
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryFailure(e.toString()));
    }
  }
}
