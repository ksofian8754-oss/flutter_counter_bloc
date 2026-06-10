import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_counter_bloc/product/bloc/product_bloc.dart';
import 'package:flutter_counter_bloc/product/repository/product_repository.dart';
import 'package:flutter_counter_bloc/product/view/product_view.dart';
import 'package:http/http.dart' as http;

class ProductPage extends StatelessWidget {
  const ProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductBloc(
        productRepository: ProductRepository(httpClient: http.Client()),
      )..add(ProductFetched()),
      child: const ProductView(),
    );
  }
}
