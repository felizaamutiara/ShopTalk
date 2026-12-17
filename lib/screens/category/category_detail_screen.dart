
import 'package:flutter/material.dart';

import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../services/category_service.dart';
import '../../services/product_service.dart';

class CategoryDetailScreen extends StatefulWidget {
  final int categoryId;

  const CategoryDetailScreen({
    super.key,
    required this.categoryId,
  });

  @override
  State<CategoryDetailScreen> createState() =>
      _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  Category? category;
  List<Product> products = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadCategoryDetail();
  }

  Future<void> loadCategoryDetail() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final categoryData = await CategoryService.getCategoryById(
        widget.categoryId,
      );

      final productData =
          await ProductService.getProductsByCategory(
        widget.categoryId,
      );

      if (!mounted) return;

      setState(() {
        category = Category.fromJson(categoryData);
        products = productData;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Widget buildProductCard(Product product) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: product.imageUrl != null &&
                product.imageUrl!.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  product.imageUrl!,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.image, size: 40),
                ),
              )
            : const CircleAvatar(
                backgroundColor: Color(0xFFFCE0D9),
                child: Icon(Icons.inventory_2_outlined),
              ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Rp ${product.price.toStringAsFixed(0)}'
          '\nStok: ${product.stock}',
        ),
        isThreeLine: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(
        title: const Text('Detail Kategori'),
        backgroundColor: const Color(0xFFFFF8F5),
        foregroundColor: Colors.black,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Gagal memuat data: $errorMessage'),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: loadCategoryDetail,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : category == null
                  ? const Center(
                      child: Text('Kategori tidak ditemukan.'),
                    )
                  : RefreshIndicator(
                      onRefresh: loadCategoryDetail,
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Text(
                            category!.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            category!.description ??
                                'Tidak ada deskripsi kategori.',
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Produk dalam Kategori Ini',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (products.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 30),
                              child: Center(
                                child: Text(
                                  'Belum ada produk dalam kategori ini.',
                                ),
                              ),
                            )
                          else
                            ...products.map(buildProductCard),
                        ],
                      ),
                    ),
    );
  }
}
