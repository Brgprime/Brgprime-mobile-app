/// BRG Prime App Constants
/// Nigeria's premier property listing platform — sell, buy, rent, lease & more
library;

/// User role enumeration for role-based access control
enum UserRole {
  admin(0, 'Admin'),
  agent(1, 'Agent'),
  user(2, 'User'),
  buyer(3, 'Buyer'),
  renter(4, 'Renter');

  const UserRole(this.value, this.displayName);

  final int value;
  final String displayName;

  static UserRole fromValue(int value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.user,
    );
  }
}

/// Property type enumeration
enum PropertyType {
  apartment('Apartment'),
  house('House'),
  duplex('Duplex'),
  bungalow('Bungalow'),
  terrace('Terrace'),
  penthouse('Penthouse'),
  studio('Studio'),
  selfContain('Self Contain'),
  roomAndParlour('Room and Parlour'),
  miniFlat('Mini Flat'),
  flat('Flat'),
  mansion('Mansion'),
  commercial('Commercial'),
  land('Land'),
  other('Other');

  const PropertyType(this.displayName);

  final String displayName;

  /// Parses the web/mock-data string key (e.g. 'apartment') to the enum.
  static PropertyType fromKey(String key) {
    return PropertyType.values.firstWhere(
      (t) => t.name == key,
      orElse: () => PropertyType.other,
    );
  }
}

/// Listing type enumeration
enum ListingType {
  rent('For Rent'),
  sale('For Sale'),
  lease('For Lease'),
  shortlet('Shortlet'),
  commercialRent('Commercial Rent'),
  commercialSale('Commercial Sale'),
  land('Land for Sale'),
  landLease('Land for Lease'),
  jointVenture('Joint Venture');

  const ListingType(this.displayName);

  final String displayName;

  bool get isRental => this == rent || this == shortlet || this == commercialRent || this == lease || this == landLease;
  bool get isSale => this == sale || this == commercialSale || this == land;
  bool get isCommercial => this == commercialRent || this == commercialSale;
  bool get isLand => this == land || this == landLease;

  /// Parses the web/mock-data string key (e.g. 'rent', 'commercialRent') to the enum.
  static ListingType fromKey(String key) {
    return ListingType.values.firstWhere(
      (t) => t.name == key,
      orElse: () => ListingType.rent,
    );
  }

  /// Short pill label shown on property cards (top-left badge).
  String get cardLabel {
    switch (this) {
      case ListingType.rent:
        return 'For Rent';
      case ListingType.sale:
        return 'For Sale';
      case ListingType.lease:
        return 'For Lease';
      case ListingType.shortlet:
        return 'Shortlet';
      case ListingType.commercialRent:
      case ListingType.commercialSale:
        return 'Commercial';
      case ListingType.land:
      case ListingType.landLease:
        return 'Land';
      case ListingType.jointVenture:
        return 'Joint Venture';
    }
  }

  /// Price suffix: '/yr' for rentals & leases, '/night' for shortlet, '' for sales.
  String get priceSuffix {
    if (this == ListingType.shortlet) return '/night';
    if (this == ListingType.rent ||
        this == ListingType.lease ||
        this == ListingType.commercialRent ||
        this == ListingType.landLease) {
      return '/yr';
    }
    return '';
  }
}

/// Nigerian locations for property listings
class NigerianLocations {
  NigerianLocations._();

  /// Popular Lagos locations
  static const List<String> lagosLocations = [
    'Lekki',
    'Victoria Island',
    'Ikoyi',
    'Ajah',
    'Surulere',
    'Ikeja',
    'Yaba',
    'Gbagada',
    'Magodo',
    'Maryland',
    'Ogba',
    'Festac',
    'Apapa',
    'Ogudu',
    'Ketu',
    'Ojodu',
    'Sangotedo',
    'Ibeju-Lekki',
    'Epe',
    'Badagry',
  ];

  /// Major Nigerian cities
  static const List<String> majorCities = [
    'Lagos',
    'Abuja',
    'Port Harcourt',
    'Ibadan',
    'Kano',
    'Kaduna',
    'Benin City',
    'Enugu',
    'Calabar',
    'Uyo',
    'Warri',
    'Owerri',
  ];

  /// All available locations (Lagos areas as default)
  static const List<String> allLocations = lagosLocations;
}

/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Information
  static const String appName = 'BRG Prime';
  static const String appTagline = 'Buy. Sell. Rent. Lease.';
  static const String appDescription =
      'Nigeria\'s premier property marketplace — sell, buy, rent, lease, and more.';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String apiBaseUrl = 'https://api.brgprime.ng';
  static const String apiVersion = 'v1';
  static const Duration apiTimeout = Duration(seconds: 30);

  // Base URL of the BRG Prime REST backend (path-prefixed with /api).
  // Live backend on Render — works from an emulator or a real device.
  // For local backend dev instead, use 'http://10.0.2.2:4000/api' (Android
  // emulator) or 'http://localhost:4000/api' (iOS simulator).
  static const String apiUrl = 'https://brg-prime-api.onrender.com/api';

  // Where Paystack sends the browser after checkout. Must match the backend's
  // PAYSTACK_CALLBACK_URL — the in-app WebView watches for this URL to know
  // checkout finished, then reads `?reference=` off it and verifies.
  static const String paystackCallbackUrl = 'https://brgprime.com/subscriptions';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String onboardingKey = 'onboarding_completed';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 50;
  static const int phoneNumberLength = 11;
  static const int otpLength = 6;
  static const Duration otpExpiry = Duration(minutes: 5);

  // Image Configuration
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxPropertyImages = 10;
  static const List<String> allowedImageFormats = ['jpg', 'jpeg', 'png'];

  // Price Range (in Naira)
  static const double minRentPrice = 50000;
  static const double maxRentPrice = 50000000;
  static const double minSalePrice = 1000000;
  static const double maxSalePrice = 5000000000;

  // Property Defaults
  static const int minBedrooms = 0;
  static const int maxBedrooms = 10;
  static const int minBathrooms = 1;
  static const int maxBathrooms = 10;

  // Lease Status
  static const String leaseStatusActive = 'Active';
  static const String leaseStatusExpired = 'Expired';
  static const String leaseStatusPending = 'Pending';
  static const String leaseStatusTerminated = 'Terminated';

  // Payment Status
  static const String paymentStatusPaid = 'Paid';
  static const String paymentStatusPending = 'Pending';
  static const String paymentStatusOverdue = 'Overdue';
  static const String paymentStatusPartial = 'Partial';

  // Currency
  static const String currencySymbol = '\u20A6';
  static const String currencyCode = 'NGN';

  // Date Formats
  static const String dateFormat = 'dd MMM yyyy';
  static const String dateTimeFormat = 'dd MMM yyyy, hh:mm a';
  static const String timeFormat = 'hh:mm a';

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Layout
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultRadius = 12.0;
  static const double smallRadius = 8.0;
  static const double largeRadius = 20.0;
}