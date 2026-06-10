import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_counter_bloc/category/bloc/category_bloc.dart';
import 'package:flutter_counter_bloc/category/model/category_model.dart';
import 'package:http/http.dart' show read;

class CategoryEdit extends StatefulWidget {
  final CategoryModel? category;
  const CategoryEdit({super.key, this.category});

  @override
  State<CategoryEdit> createState() => _CategoryEditState();
}

class _CategoryEditState extends State<CategoryEdit> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController descriptionController;

  bool get isEdit => widget.category != null;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.category?.name ?? '');
    descriptionController = TextEditingController(text: widget.category?.description ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final bloc = context.read<CategoryBloc>();
    if (isEdit) {
      bloc.add(CategoryUpdated(
        id: widget.category!.id,
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
      ));
    } else {
      bloc.add(CategoryCreated(
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
      ));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(isEdit ? 'Edit Category' : 'Tambah Category'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nama category'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                maxLines: 3,
                validator: (value) => value == null || value.trim().isEmpty ? 'Deskripsi wajib diisi' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(onPressed: _submit, child: Text(isEdit ? 'Update' : 'Simpan')),
      ],
    );
  }
}
