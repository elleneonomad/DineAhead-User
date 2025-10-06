import 'package:dinengo/Models/food_review_model.dart';
import 'package:dinengo/Models/message_model.dart';
import 'package:dinengo/Models/table_model.dart';

class Restaurant {
  final String id;
  final String name;
  final String description;
  final String imagePath; // ⚠️ we’ll keep for compatibility (use cover)
  final String cover;
  final double rating;
  final int reviewCount;
  final List<String> tags;
  final String deliveryTime;
  final String priceLevel;
  final bool freeDelivery;
  final String address;
  final String phoneNumber;
  final bool isOpen;
  final Map<String, String> operatingHours;
  final Map<String, double> location;
  final List<String> discounts;
  final List<MenuItem> menu;
  // final bool isDeliveryOnly;
  final int? totalSeats;
  final int? availableSeats;
  final List<ChatMessage> chatHistory;
  final List<TableModel> tables;

  Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.imagePath,
    required this.rating,
    required this.reviewCount,
    required this.tags,
    required this.deliveryTime,
    required this.priceLevel,
    required this.freeDelivery,
    required this.address,
    required this.phoneNumber,
    required this.isOpen,
    required this.operatingHours,
    required this.location,
    required this.discounts,
    required this.menu,
    // required this.isDeliveryOnly,
    this.totalSeats,
    this.availableSeats,
    this.chatHistory = const [],
    required this.tables,
    required this.cover,
  });

  double get averageMenuPrice {
    if (menu.isEmpty) return 0;
    final total = menu.fold(0.0, (sum, item) => sum + item.price);
    return total / menu.length;
  }

  /// ✅ New factory method
  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'].toString(),
      name: json['name'] ?? "",
      description: json['description'] ?? "",
      imagePath: json['cover'] ?? "", // fallback
      cover: json['cover'] ?? "",
      rating: (json['rating'] ?? 4.5).toDouble(), // backend doesn’t send rating yet
      reviewCount: json['review_count'] ?? 0,
      tags: (json['cuisines'] as List<dynamic>?)
              ?.map((c) => c['name'].toString())
              .toList() ??
          [],
      deliveryTime:
          "${json['time_start'] ?? ''} - ${json['time_close'] ?? ''}",
      priceLevel: json['price_level']?['name'] ?? "",
      freeDelivery: false, // backend doesn’t send, set default
      address: json['address'] ?? "",
      phoneNumber: json['contact'] ?? "",
      isOpen: true, // backend doesn’t send, assume true
      operatingHours: {}, // backend doesn’t send, leave empty
      location: {
        "lat": double.tryParse(json['latitute'] ?? "0") ?? 0,
        "lng": double.tryParse(json['longitude'] ?? "0") ?? 0,
      },
      discounts: [], // backend doesn’t send, leave empty
      menu: [], // you can fetch menu with another endpoint later
      // isDeliveryOnly: false, // backend doesn’t send, default
      totalSeats: null,
      availableSeats: null,
      tables: [],
    );
  }
}


class MenuItem {
  final String id;
  final String name;
  final String? description;
  final String imageUrl;
  final double price;
  final double? originalPrice;
  final String? category;
  final String? restaurantId;
  final String? restaurantName;
  final List<CustomizationOption>? customizations;
  final List<Review> reviews;

  MenuItem({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    this.originalPrice,
    this.description,
    this.category,
    this.restaurantId,
    this.restaurantName,
    this.customizations,
    this.reviews = const [],
  });
}

class CustomizationOption {
  final String name;
  final List<String> choices;

  CustomizationOption({
    required this.name,
    required this.choices,
  });
}
