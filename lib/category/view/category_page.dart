import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_counter_bloc/category/bloc/category_bloc.dart';
import 'package:flutter_counter_bloc/category/repository/category_repository.dart';
import 'package:flutter_counter_bloc/category/view/category_view.dart';
import 'package:http/http.dart' as http;

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CategoryBloc(
        categoryRepository: CategoryRepository(httpClient: http.Client()),
      )..add(CategoryFetched()),
      child: const CategoryView(),
    );
  }
}
