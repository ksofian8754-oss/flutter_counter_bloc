import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_counter_bloc/core/widgets/app.drawer.dart';
import 'package:flutter_counter_bloc/product/bloc/product_bloc.dart';
import 'package:flutter_counter_bloc/product/model/product_model.dart';
import 'package:flutter_counter_bloc/product/view/product_edit.dart';

class ProductView extends StatefulWidget {
  const ProductView({super.key});

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView> {
  final TextEditingController _searchController = TextEditingController();
  String _keyword = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ProductModel> _filterProducts(List<ProductModel> products) {
    final keyword = _keyword.trim().toLowerCase();
    if (keyword.isEmpty) return products;

    return products.where((product) {
      final id = product.id.toString().toLowerCase();
      final idCategory = product.idCategory.toString().toLowerCase();
      final name = product.name.toLowerCase();
      final description = product.description.toLowerCase();
      final categoryName = product.categoryName.toLowerCase();
      final stock = product.stock.toString().toLowerCase();
      final expired = product.expired.toLowerCase();
      final available = product.available ? 'tersedia available true' : 'tidak tersedia unavailable false';

      return id.contains(keyword) ||
          idCategory.contains(keyword) ||
          name.contains(keyword) ||
          description.contains(keyword) ||
          categoryName.contains(keyword) ||
          stock.contains(keyword) ||
          expired.contains(keyword) ||
          available.contains(keyword);
    }).toList();
  }

  void _openForm(BuildContext context, {ProductModel? product}) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<ProductBloc>(),
        child: ProductEdit(product: product),
      ),
    );
  }

  void _confirmDelete(BuildContext context, ProductModel product) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Product'),
        content: Text('Yakin ingin menghapus ${product.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              context.read<ProductBloc>().add(ProductDeleted(product.id));
            },
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context, ProductModel product) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFFF8FAFC),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.inventory_2_rounded, color: Color(0xFF4B5563)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      Text('ID Product: ${product.id}'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoChip(icon: Icons.category_rounded, text: '${product.categoryName} (${product.idCategory})'),
                _InfoChip(icon: Icons.inventory_rounded, text: 'Stock ${product.stock}'),
                _InfoChip(
                  icon: product.available ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  text: product.available ? 'Tersedia' : 'Tidak tersedia',
                ),
                _InfoChip(icon: Icons.event_rounded, text: product.expired.isEmpty ? '-' : product.expired),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Deskripsi',
              style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF374151)),
            ),
            const SizedBox(height: 8),
            Text(
              product.description.isEmpty ? '-' : product.description,
              style: const TextStyle(height: 1.5, color: Color(0xFF4B5563)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductBloc, ProductState>(
      listener: (context, state) {
        if (state is ProductSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        }
        if (state is ProductFailure) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error)));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Product')),
        drawer: const AppDrawer(),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah'),
        ),
        body: BlocBuilder<ProductBloc, ProductState>(
          builder: (context, state) {
            if (state is ProductLoading) return const Center(child: CircularProgressIndicator());
            if (state is ProductLoaded) {
              final filteredProducts = _filterProducts(state.products);

              return RefreshIndicator(
                onRefresh: () async => context.read<ProductBloc>().add(ProductFetched()),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  itemCount: filteredProducts.isEmpty ? 2 : filteredProducts.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _SearchField(
                        controller: _searchController,
                        hintText: 'Cari product berdasarkan nama, category, stock, atau ID...',
                        onChanged: (value) => setState(() => _keyword = value),
                        onClear: () {
                          _searchController.clear();
                          setState(() => _keyword = '');
                        },
                      );
                    }

                    if (state.products.isEmpty) {
                      return const _EmptyState(text: 'Product masih kosong');
                    }

                    if (filteredProducts.isEmpty) {
                      return const _EmptyState(text: 'Product tidak ditemukan');
                    }

                    final product = filteredProducts[index - 1];
                    return _ProductCard(
                      product: product,
                      onTap: () => _showDetail(context, product),
                      onEdit: () => _openForm(context, product: product),
                      onDelete: () => _confirmDelete(context, product),
                    );
                  },
                ),
              );
            }
            if (state is ProductFailure) return Center(child: Text(state.error));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchField({
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF6B7280)),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded, color: Color(0xFF6B7280)),
                ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProductCard({
    required this.product,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.04),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.inventory_2_rounded, color: Color(0xFF4B5563)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        product.description.isEmpty ? '-' : product.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF6B7280), height: 1.35),
                      ),
                    ],
                  ),
                ),
                _SmallAction(icon: Icons.edit_rounded, onTap: onEdit),
                const SizedBox(width: 6),
                _SmallAction(icon: Icons.delete_outline_rounded, onTap: onDelete),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoChip(icon: Icons.category_rounded, text: product.categoryName.isEmpty ? '-' : product.categoryName),
                _InfoChip(icon: Icons.inventory_rounded, text: 'Stock ${product.stock}'),
                _InfoChip(
                  icon: product.available ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  text: product.available ? 'Tersedia' : 'Tidak tersedia',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: const Color(0xFF4B5563)),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF4B5563),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SmallAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, size: 20, color: const Color(0xFF4B5563)),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String text;
  const _EmptyState({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 72),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.inbox_rounded, color: Color(0xFF6B7280), size: 38),
            ),
            const SizedBox(height: 12),
            Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
