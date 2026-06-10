import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_counter_bloc/category/bloc/category_bloc.dart';
import 'package:flutter_counter_bloc/category/model/category_model.dart';
import 'package:http/http.dart' show read;

class CategoryDelete extends StatelessWidget {
  final CategoryModel category;
  const CategoryDelete({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Hapus Category'),
      content: Text('Yakin ingin menghapus ${category.name}?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(
          onPressed: () {
            context.read<CategoryBloc>().add(CategoryDeleted(category.id));
            Navigator.pop(context);
          },
          child: const Text('Hapus'),
        ),
      ],
    );
  }
}
