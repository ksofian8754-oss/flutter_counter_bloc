import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_counter_bloc/category/model/category_model.dart';
import 'package:flutter_counter_bloc/category/repository/category_repository.dart';
import 'package:flutter_counter_bloc/product/bloc/product_bloc.dart';
import 'package:flutter_counter_bloc/product/model/product_model.dart';
import 'package:http/http.dart' as http;

class ProductEdit extends StatefulWidget {
  final ProductModel? product;
  const ProductEdit({super.key, this.product});

  @override
  State<ProductEdit> createState() => _ProductEditState();
}

class _ProductEditState extends State<ProductEdit> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController descriptionController;
  late final TextEditingController stockController;
  late final TextEditingController expiredController;
  int? selectedCategoryId;
  bool available = true;
  late Future<List<CategoryModel>> categoryFuture;

  bool get isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.product?.name ?? '');
    descriptionController = TextEditingController(text: widget.product?.description ?? '');
    stockController = TextEditingController(text: widget.product?.stock.toString() ?? '0');
    expiredController = TextEditingController(text: widget.product?.expired ?? '');
    selectedCategoryId = widget.product?.idCategory;
    available = widget.product?.available ?? true;
    categoryFuture = CategoryRepository(httpClient: http.Client()).getCategories();
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    stockController.dispose();
    expiredController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      expiredController.text = picked.toIso8601String();
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (selectedCategoryId == null) return;

    final bloc = context.read<ProductBloc>();
    if (isEdit) {
      bloc.add(ProductUpdated(
        id: widget.product!.id,
        idCategory: selectedCategoryId!,
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        available: available,
        stock: int.tryParse(stockController.text.trim()) ?? 0,
        expired: expiredController.text.trim(),
      ));
    } else {
      bloc.add(ProductCreated(
        idCategory: selectedCategoryId!,
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        available: available,
        stock: int.tryParse(stockController.text.trim()) ?? 0,
        expired: expiredController.text.trim(),
      ));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(isEdit ? 'Edit Product' : 'Tambah Product'),
      content: FutureBuilder<List<CategoryModel>>(
        future: categoryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(height: 90, child: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError) return Text('Gagal mengambil category: ${snapshot.error}');
          final categories = snapshot.data ?? [];
          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: categories.any((e) => e.id == selectedCategoryId) ? selectedCategoryId : null,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: categories.map((category) {
                      return DropdownMenuItem(value: category.id, child: Text(category.name));
                    }).toList(),
                    onChanged: (value) => setState(() => selectedCategoryId = value),
                    validator: (value) => value == null ? 'Category wajib dipilih' : null,
                  ),
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nama product'),
                    validator: (value) => value == null || value.trim().isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                    maxLines: 2,
                    validator: (value) => value == null || value.trim().isEmpty ? 'Deskripsi wajib diisi' : null,
                  ),
                  TextFormField(
                    controller: stockController,
                    decoration: const InputDecoration(labelText: 'Stock'),
                    keyboardType: TextInputType.number,
                    validator: (value) => int.tryParse(value ?? '') == null ? 'Stock harus angka' : null,
                  ),
                  TextFormField(
                    controller: expiredController,
                    readOnly: true,
                    decoration: const InputDecoration(labelText: 'Expired', suffixIcon: Icon(Icons.calendar_month)),
                    onTap: _pickDate,
                    validator: (value) => value == null || value.trim().isEmpty ? 'Expired wajib diisi' : null,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Available'),
                    value: available,
                    onChanged: (value) => setState(() => available = value),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(onPressed: _submit, child: Text(isEdit ? 'Update' : 'Simpan')),
      ],
    );
  }
}
