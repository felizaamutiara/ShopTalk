
import 'package:flutter/material.dart';

import '../../models/product_model.dart';
import '../../models/review_model.dart';
import '../../services/product_service.dart';
import '../../services/review_service.dart';
import '../../services/mola_service.dart';
import '../../services/cart_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;

  const ProductDetailScreen({
    super.key,
    required this.productId,
  });

  @override
  State<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState
    extends State<ProductDetailScreen> {
  Product? product;
  bool isLoading = true;
  String? errorMessage;

  List<Review> reviews = [];

  String? currentUserName;
  bool isLoadingProfile = true;

  final TextEditingController reviewController =
      TextEditingController();

  int selectedRating = 5;
  bool isSaving = false;
  bool isAddingToCart = false;

  @override
  void initState() {
    super.initState();
    loadProduct();
    loadReviews();
    loadCurrentUser();
  }

  @override
  void dispose() {
    reviewController.dispose();
    super.dispose();
  }

  Future<void> loadProduct() async {
    try {
      final result = await ProductService.getProductById(
        widget.productId,
      );

      if (!mounted) return;

      setState(() {
        product = result;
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

  Future<void> loadCurrentUser() async {
    try {
      final response = await MolaService.get(
        '/profile',
        requiresAuth: true,
      );

      final data = response is Map ? response['data'] : null;
      final user = data is Map ? data['user'] : null;

      String? name;

      if (user is Map) {
        name = user['name']?.toString();
      }

      if (!mounted) return;

      setState(() {
        currentUserName =
            name != null && name.trim().isNotEmpty
                ? name.trim()
                : null;
        isLoadingProfile = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingProfile = false;
      });
    }
  }

  Future<void> loadReviews() async {
    try {
      final result = await ReviewService.getReviews(
        widget.productId,
      );

      if (!mounted) return;

      setState(() {
        reviews = result;
      });
    } catch (e) {
      // Ulasan gagal dimuat, tetapi detail produk tetap ditampilkan.
    }
  }

  Future<void> addToCart() async {
    if (product == null || isAddingToCart) return;

    setState(() {
      isAddingToCart = true;
    });

    try {
      await CartService.addToCart(
        productId: product!.id,
        quantity: 1,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk berhasil ditambahkan ke keranjang!'),
          backgroundColor: Color(0xFFE88778),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menambahkan ke keranjang: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isAddingToCart = false;
        });
      }
    }
  }

  double get averageRating {
    if (reviews.isEmpty) return 0;

    final total = reviews.fold<int>(
      0,
      (sum, review) => sum + review.rating,
    );

    return total / reviews.length;
  }

  Future<void> submitReview() async {
    if (isLoadingProfile) return;

    if (currentUserName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nama akun tidak ditemukan. Silakan login ulang.',
          ),
        ),
      );
      return;
    }

    if (reviewController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ulasan tidak boleh kosong.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final newReview = Review(
        productId: widget.productId,
        username: currentUserName!,
        rating: selectedRating,
        comment: reviewController.text.trim(),
        createdAt: DateTime.now(),
      );

      await ReviewService.addReview(newReview);

      reviewController.clear();

      if (!mounted) return;

      setState(() {
        selectedRating = 5;
        isSaving = false;
      });

      await loadReviews();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ulasan berhasil ditambahkan!'),
          backgroundColor: Color(0xFFE88778),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan ulasan: $e'),
        ),
      );
    }
  }

  Widget buildStars(int rating, {double size = 22}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star : Icons.star_border,
          color: const Color(0xFFE9A23B),
          size: size,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF8F5),
        elevation: 0,
        title: const Text(
          'Product Detail',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFE88778),
              ),
            )
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(errorMessage!),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            isLoading = true;
                            errorMessage = null;
                          });
                          loadProduct();
                        },
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : product == null
                  ? const Center(
                      child: Text('Produk tidak ditemukan'),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 300,
                            width: double.infinity,
                            color: Colors.white,
                            child: product!.imageUrl != null &&
                                    product!.imageUrl!.isNotEmpty
                                ? Image.network(
                                    product!.imageUrl!,
                                    fit: BoxFit.contain,
                                    webHtmlElementStrategy:
                                        WebHtmlElementStrategy.fallback,
                                    errorBuilder:
                                        (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.image_not_supported,
                                        size: 70,
                                        color: Colors.grey,
                                      );
                                    },
                                  )
                                : const Icon(
                                    Icons.shopping_bag_outlined,
                                    size: 70,
                                    color: Colors.grey,
                                  ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                if (product!.categoryName != null)
                                  Text(
                                    product!.categoryName!,
                                    style: const TextStyle(
                                      color: Color(0xFFE88778),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                Text(
                                  product!.name,
                                  style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Rp ${product!.price.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    color: Color(0xFFE88778),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
Text(
  'Stok tersedia: ${product!.stock}',
  style: const TextStyle(
    fontSize: 14,
    color: Colors.black54,
  ),
),
                                const SizedBox(height: 20),

                                // Tombol tambah ke keranjang
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton.icon(
                                    onPressed: isAddingToCart || product!.stock <= 0
    ? null
    : addToCart,
                                    icon: isAddingToCart
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.shopping_cart_outlined,
                                          ),
                                    label: Text(
  isAddingToCart
      ? 'Menambahkan...'
      : product!.stock <= 0
          ? 'Stok Habis'
          : 'Tambah ke Keranjang',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          const Color(0xFFE88778),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 24),
                                const Text(
                                  'Description',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  product!.description.isNotEmpty
                                      ? product!.description
                                      : 'Tidak ada deskripsi produk.',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Colors.black87,
                                    height: 1.6,
                                  ),
                                ),
                                const SizedBox(height: 30),
                                const Divider(),
                                const Text(
                                  'Product Reviews',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        averageRating.toStringAsFixed(1),
                                        style: const TextStyle(
                                          fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFE88778),
                                        ),
                                      ),
                                      buildStars(
                                        averageRating.round(),
                                        size: 25,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${reviews.length} ulasan',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                const Text(
                                  'Write a Review',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.person_outline,
                                        color: Color(0xFFE88778),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          isLoadingProfile
                                              ? 'Memuat nama akun...'
                                              : currentUserName ??
                                                  'Nama akun tidak tersedia',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Beri Rating',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: List.generate(5, (index) {
                                    return IconButton(
                                      onPressed: () {
                                        setState(() {
                                          selectedRating = index + 1;
                                        });
                                      },
                                      icon: Icon(
                                        index < selectedRating
                                            ? Icons.star
                                            : Icons.star_border,
                                        color: const Color(0xFFE9A23B),
                                        size: 30,
                                      ),
                                    );
                                  }),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: reviewController,
                                  maxLines: 4,
                                  decoration: InputDecoration(
                                    hintText:
                                        'Ceritakan rasa, kualitas, atau pengalamanmu...',
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: isSaving ||
                                            isLoadingProfile ||
                                            currentUserName == null
                                        ? null
                                        : submitReview,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          const Color(0xFFE88778),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: isSaving
                                        ? const CircularProgressIndicator(
                                            color: Colors.white,
                                          )
                                        : const Text(
                                            'Kirim Ulasan',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 30),
                                const Text(
                                  'Customer Reviews',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                if (reviews.isEmpty)
                                  const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(20),
                                      child: Text(
                                        'Belum ada ulasan untuk produk ini.',
                                        style: TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  ...reviews.map((review) {
                                    return Container(
                                      width: double.infinity,
                                      margin: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            review.username,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          buildStars(
                                            review.rating,
                                            size: 18,
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            review.comment,
                                            style: const TextStyle(
                                              height: 1.5,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            '${review.createdAt.day}/${review.createdAt.month}/${review.createdAt.year}',
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }
}
