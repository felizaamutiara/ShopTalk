
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../services/product_service.dart';
import '../../services/category_service.dart';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() =>
      _ProductManagementScreenState();
}

class _ProductManagementScreenState
    extends State<ProductManagementScreen> {
  final Color primaryColor = const Color(0xFFE88778);

  List<Product> products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    setState(() => isLoading = true);

    try {
      final result = await ProductService.getProducts();
      if (!mounted) return;
      setState(() {
        products = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat produk: $e')),
      );
    }
  }

  Future<void> showProductForm({Product? product}) async {
    List<Category> categories = [];

    try {
      final result = await CategoryService.getCategories();
      categories = result
          .map((item) => Category.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat kategori: $e')),
      );
      return;
    }

    if (!mounted) return;

    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(
      text: product?.name ?? '',
    );
    final skuController = TextEditingController(
      text: product?.sku ?? '',
    );
    final descriptionController = TextEditingController(
      text: product?.description ?? '',
    );
    final priceController = TextEditingController(
      text: product?.price.toString() ?? '',
    );
    final stockController = TextEditingController(
      text: product?.stock.toString() ?? '',
    );

    int? selectedCategoryId = product?.categoryId;
    XFile? selectedImage;
    bool isSaving = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickImage() async {
              final picker = ImagePicker();
              final image = await picker.pickImage(
                source: ImageSource.gallery,
              );

              if (image == null) return;

              final size = await image.length();

              if (size > 2 * 1024 * 1024) {
if (!context.mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Ukuran gambar maksimal 2 MB.'),
                  ),
                );
                return;
              }

              setDialogState(() {
                selectedImage = image;
              });
            }

            Future<void> saveProduct() async {
              if (!formKey.currentState!.validate()) return;

              setDialogState(() => isSaving = true);

              try {
                final name = nameController.text.trim();
                final sku = skuController.text.trim();
                final description =
                    descriptionController.text.trim();
                final price =
                    double.parse(priceController.text.trim());
                final stock =
                    int.parse(stockController.text.trim());

                if (product == null) {
                  await ProductService.createProduct(
                    name: name,
                    sku: sku,
                    description: description,
                    price: price,
                    stock: stock,
                    categoryId: selectedCategoryId,
                    image: selectedImage,
                  );
                } else {
                  await ProductService.updateProduct(
                    id: product.id,
                    name: name,
                    sku: sku,
                    description: description,
                    price: price,
                    stock: stock,
                    categoryId: selectedCategoryId,
                    image: selectedImage,
                  );
                }

                if (!dialogContext.mounted) return;
Navigator.pop(dialogContext);
await loadProducts();

if (!mounted) return;
ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(
                      product == null
                          ? 'Produk berhasil ditambahkan.'
                          : 'Produk berhasil diperbarui.',
                    ),
                  ),
                );
              } catch (e) {
                setDialogState(() => isSaving = false);
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(content: Text('Gagal menyimpan produk: $e')),
                );
              }
            }

            return AlertDialog(
              title: Text(
                product == null ? 'Tambah Produk' : 'Edit Produk',
              ),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Produk',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Nama produk wajib diisi'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: skuController,
                          decoration: const InputDecoration(
                            labelText: 'SKU',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'SKU wajib diisi'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: descriptionController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Deskripsi',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: priceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Harga',
                            prefixText: 'Rp ',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final number =
                                double.tryParse(value ?? '');
                            if (number == null || number < 0) {
                              return 'Masukkan harga yang valid';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: stockController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Stok',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final number = int.tryParse(value ?? '');
                            if (number == null || number < 0) {
                              return 'Masukkan stok yang valid';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<int>(
                          initialValue: selectedCategoryId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Kategori Produk',
                            border: OutlineInputBorder(),
                          ),
                          items: categories.map((category) {
                            return DropdownMenuItem<int>(
                              value: category.id,
                              child: Text(category.name),
                            );
                          }).toList(),
                          onChanged: (value) {
                            selectedCategoryId = value;
                          },
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: isSaving ? null : pickImage,
                            icon: const Icon(Icons.image_outlined),
                            label: Text(
                              selectedImage == null
                                  ? 'Pilih Gambar Produk'
                                  : selectedImage!.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        if (selectedImage != null)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              'Gambar baru dipilih.',
                              style: TextStyle(color: Colors.green),
                            ),
                          ),
                        if (product?.imageUrl != null &&
                            selectedImage == null)
                          const Text(
                            'Gambar lama akan dipertahankan jika tidak memilih gambar baru.',
                            style: TextStyle(fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isSaving ? null : saveProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    skuController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    stockController.dispose();
  }

  Future<void> deleteProduct(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text(
          'Yakin ingin menghapus ${product.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ProductService.deleteProduct(product.id);
      await loadProducts();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk berhasil dihapus.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus produk: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(
        title: const Text('Kelola Produk'),
        backgroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showProductForm(),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : products.isEmpty
              ? const Center(
                  child: Text('Belum ada produk. Tambahkan produk pertama.'),
                )
              : RefreshIndicator(
                  onRefresh: loadProducts,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];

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
                                    width: 55,
                                    height: 55,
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
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            'Rp ${product.price.toStringAsFixed(0)}'
                            '\nStok: ${product.stock}'
                            '\nKategori: ${product.categoryName ?? '-'}',
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                showProductForm(product: product);
                              } else if (value == 'delete') {
                                deleteProduct(product);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Hapus'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
