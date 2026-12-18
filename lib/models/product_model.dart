/// Model nested object `rating` pada response produk FakeStore API.
class RatingModel {
  final double rate;
  final int count;

  const RatingModel({
    required this.rate,
    required this.count,
  });

  /// Deserialisasi null-safe yang tahan terhadap nilai int maupun double.
  factory RatingModel.fromJson(Map<String, dynamic> json) {
    return RatingModel(
      rate: ProductModel._parseDouble(json['rate']),
      count: ProductModel._parseInt(json['count']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'rate': rate,
      'count': count,
    };
  }
}

/// Model utama produk FakeStore API dengan null-safe deserialization.
class ProductModel {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final RatingModel rating;

  const ProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
  });

  /// [PROSES] Konversi aman dari JSON dinamis ke ProductModel bertipe statis.
  /// Menangani nested object `rating` serta angka `price`/`rate` berupa int maupun double.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawRating = json['rating'];
    final RatingModel parsedRating = rawRating is Map<String, dynamic>
        ? RatingModel.fromJson(rawRating)
        : rawRating is Map
            ? RatingModel.fromJson(Map<String, dynamic>.from(rawRating))
            : const RatingModel(rate: 0.0, count: 0);

    return ProductModel(
      id: _parseInt(json['id']),
      title: _parseString(json['title'], fallback: 'Produk Tanpa Judul'),
      price: _parseDouble(json['price']),
      description: _parseString(
        json['description'],
        fallback: 'Deskripsi produk belum tersedia.',
      ),
      category: _parseString(json['category'], fallback: 'uncategorized'),
      image: _parseString(json['image'], fallback: ''),
      rating: parsedRating,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'price': price,
      'description': description,
      'category': category,
      'image': image,
      'rating': rating.toJson(),
    };
  }

  /// Format harga dolar Amerika dengan dua angka desimal.
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';

  /// Format label kategori rapi untuk badge antarmuka.
  String get displayCategory {
    if (category.trim().isEmpty) return 'Umum';
    return category
        .split(' ')
        .map((word) => word.isEmpty
            ? ''
            : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  static double _parseDouble(dynamic value, {double fallback = 0.0}) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value.trim()) ?? fallback;
    }
    return fallback;
  }

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value.trim()) ?? fallback;
    }
    return fallback;
  }

  static String _parseString(dynamic value, {required String fallback}) {
    if (value == null) return fallback;
    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }
}
