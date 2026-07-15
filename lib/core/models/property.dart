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
  final bool isPremium;
  final bool isBoosted;
  final double rating;
  final int reviewsCount;
  final String agentName;
  final String agentAvatar;
  final DateTime createdAt;

  /// Owner-side listing status used on the "My Listings" screen.
  final String status; // Active | Pending | Sold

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
    this.isPremium = false,
    this.isBoosted = false,
    this.rating = 0.0,
    this.reviewsCount = 0,
    this.agentName = 'You',
    this.agentAvatar = 'https://i.pravatar.cc/150?u=agent',
    required this.createdAt,
    this.status = 'Active',
  });

  /// True for listings created by the current user via Add Listing.
  bool get isMine => agentName == 'You';

  /// Visibility rank used for sorting: premium (+2) above boosted (+1).
  int get visibilityRank => (isPremium ? 2 : 0) + (isBoosted ? 1 : 0);

  /// Resolves a web image path like '/properties/p01.jpeg' to a bundled asset,
  /// or returns the value unchanged for network URLs / object URLs.
  static String resolveImage(String path) {
    if (path.startsWith('/properties/')) {
      return 'assets/images$path';
    }
    return path;
  }

  /// First (cover) image resolved to a usable asset/URL path.
  String get coverImage =>
      images.isNotEmpty ? resolveImage(images.first) : '';

  List<String> get resolvedImages => images.map(resolveImage).toList();

  bool get isAsset => images.isNotEmpty && images.first.startsWith('/properties/');

  Property copyWith({
    bool? isVerified,
    String? status,
    bool? isPremium,
    bool? isBoosted,
  }) {
    return Property(
      id: id,
      title: title,
      address: address,
      description: description,
      price: price,
      listingType: listingType,
      propertyType: propertyType,
      bedrooms: bedrooms,
      bathrooms: bathrooms,
      size: size,
      yearBuilt: yearBuilt,
      furnishingStatus: furnishingStatus,
      propertyCondition: propertyCondition,
      amenities: amenities,
      images: images,
      isVerified: isVerified ?? this.isVerified,
      isRecentlyPosted: isRecentlyPosted,
      isPremium: isPremium ?? this.isPremium,
      isBoosted: isBoosted ?? this.isBoosted,
      rating: rating,
      reviewsCount: reviewsCount,
      agentName: agentName,
      agentAvatar: agentAvatar,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'address': address,
      'description': description,
      'price': price,
      'listingType': listingType.name,
      'propertyType': propertyType.name,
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
      'isPremium': isPremium,
      'isBoosted': isBoosted,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'agentName': agentName,
      'agentAvatar': agentAvatar,
      'createdAt': createdAt.toIso8601String(),
      'status': status,
    };
  }

  factory Property.fromJson(Map<String, dynamic> json) {
    // Backwards-compatible: older saved listings stored enum indices.
    final lt = json['listingType'];
    final pt = json['propertyType'];
    return Property(
      id: json['id'],
      title: json['title'],
      address: json['address'],
      description: json['description'] ?? '',
      price: (json['price'] as num).toDouble(),
      listingType: lt is int
          ? ListingType.values[lt]
          : ListingType.fromKey(lt as String),
      propertyType: pt is int
          ? PropertyType.values[pt]
          : PropertyType.fromKey(pt as String),
      bedrooms: json['bedrooms'] ?? 0,
      bathrooms: json['bathrooms'] ?? 0,
      size: (json['size'] as num?)?.toDouble(),
      yearBuilt: json['yearBuilt'],
      furnishingStatus: json['furnishingStatus'],
      propertyCondition: json['propertyCondition'],
      amenities: List<String>.from(json['amenities'] ?? []),
      images: List<String>.from(json['images'] ?? []),
      isVerified: json['isVerified'] ?? false,
      isRecentlyPosted: json['isRecentlyPosted'] ?? true,
      isPremium: json['isPremium'] ?? false,
      isBoosted: json['isBoosted'] ?? false,
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviewsCount: json['reviewsCount'] ?? json['reviewCount'] ?? 0,
      agentName: json['agentName'] ?? 'You',
      agentAvatar: json['agentAvatar'] ?? 'https://i.pravatar.cc/150?u=agent',
      createdAt: DateTime.parse(json['createdAt']),
      status: json['status'] ?? 'Active',
    );
  }

  /// Builds a Property from a mock-data map (web shape with string keys).
  factory Property.fromMock(Map<String, dynamic> m) {
    return Property(
      id: m['id'],
      title: m['title'],
      address: m['address'],
      description: m['description'] ?? '',
      price: (m['price'] as num).toDouble(),
      listingType: ListingType.fromKey(m['listingType']),
      propertyType: PropertyType.fromKey(m['propertyType']),
      bedrooms: m['bedrooms'] ?? 0,
      bathrooms: m['bathrooms'] ?? 0,
      size: (m['size'] as num?)?.toDouble(),
      yearBuilt: m['yearBuilt'],
      furnishingStatus: m['furnishingStatus'],
      propertyCondition: m['propertyCondition'],
      amenities: List<String>.from(m['amenities'] ?? []),
      images: List<String>.from(m['images'] ?? []),
      isVerified: m['isVerified'] ?? false,
      isRecentlyPosted: m['isRecentlyPosted'] ?? false,
      rating: (m['rating'] ?? 0.0).toDouble(),
      reviewsCount: m['reviewCount'] ?? 0,
      agentName: m['agentName'] ?? '',
      agentAvatar: m['agentAvatar'] ?? '',
      createdAt: DateTime.parse(m['createdAt']),
    );
  }
}
