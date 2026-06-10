import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_counter_bloc/product/bloc/product_bloc.dart';
import 'package:flutter_counter_bloc/product/model/product_model.dart';

class ProductDelete extends StatelessWidget {
  final ProductModel product;
  const ProductDelete({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Hapus Product'),
      content: Text('Yakin ingin menghapus ${product.name}?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(
          onPressed: () {
            context.read<ProductBloc>().add(ProductDeleted(product.id));
            Navigator.pop(context);
          },
          child: const Text('Hapus'),
        ),
      ],
    );
  }
}
