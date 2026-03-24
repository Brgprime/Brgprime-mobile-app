import '../constants/app_constants.dart';

class Property {
  final String id;
  final String title;
  final String address;
  final String description;
  final double price;
  final ListingType listingType;
  final PropertyType propertyType;
  final int bedrooms;
  final int bathrooms;
  final double? size;
  final int? yearBuilt;
  final String? furnishingStatus;
  final String? propertyCondition;
  final List<String> amenities;
  final List<String> images;
  final bool isVerified;
  final bool isRecentlyPosted;
  final double rating;
  final int reviewsCount;
  final DateTime createdAt;

  Property({
    required this.id,
    required this.title,
    required this.address,
    required this.description,
    required this.price,
    required this.listingType,
    required this.propertyType,
    required this.bedrooms,
    required this.bathrooms,
    this.size,
    this.yearBuilt,
    this.furnishingStatus,
    this.propertyCondition,
    this.amenities = const [],
    this.images = const [],
    this.isVerified = false,
    this.isRecentlyPosted = true,
    this.rating = 0.0,
    this.reviewsCount = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'address': address,
      'description': description,
      'price': price,
      'listingType': listingType.index,
      'propertyType': propertyType.index,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'size': size,
      'yearBuilt': yearBuilt,
      'furnishingStatus': furnishingStatus,
      'propertyCondition': propertyCondition,
      'amenities': amenities,
      'images': images,
      'isVerified': isVerified,
      'isRecentlyPosted': isRecentlyPosted,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id'],
      title: json['title'],
      address: json['address'],
      description: json['description'],
      price: json['price'].toDouble(),
      listingType: ListingType.values[json['listingType']],
      propertyType: PropertyType.values[json['propertyType']],
      bedrooms: json['bedrooms'],
      bathrooms: json['bathrooms'],
      size: json['size']?.toDouble(),
      yearBuilt: json['yearBuilt'],
      furnishingStatus: json['furnishingStatus'],
      propertyCondition: json['propertyCondition'],
      amenities: List<String>.from(json['amenities'] ?? []),
      images: List<String>.from(json['images'] ?? []),
      isVerified: json['isVerified'] ?? false,
      isRecentlyPosted: json['isRecentlyPosted'] ?? true,
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviewsCount: json['reviewsCount'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
