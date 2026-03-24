library;

/// BRG Prime Image Assets and Placeholder URLs
/// Contains all image paths and placeholder URLs for the application

class AppImages {
  AppImages._();

  // ============================================================
  // LOCAL ASSETS
  // ============================================================

  /// Base path for local image assets
  static const String _basePath = 'assets/images';
  static const String _iconPath = 'assets/icons';

  // Logo
  static const String logo = '$_basePath/logo.png';
  static const String logoWhite = '$_basePath/logo_white.png';
  static const String logoIcon = '$_basePath/logo_icon.png';

  // Icons
  static const String iconHome = '$_iconPath/home.svg';
  static const String iconSearch = '$_iconPath/search.svg';
  static const String iconFavorite = '$_iconPath/favorite.svg';
  static const String iconProfile = '$_iconPath/profile.svg';
  static const String iconNotification = '$_iconPath/notification.svg';

  // ============================================================
  // ONBOARDING IMAGES (Placeholder URLs)
  // ============================================================

  /// Onboarding image 1 - Modern apartment/home finding
  static const String onboarding1 =
      'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=800&q=80';

  /// Onboarding image 2 - Roommate matching/community
  static const String onboarding2 =
      'https://images.unsplash.com/photo-1529156069898-49953e39b3ac?w=800&q=80';

  /// Onboarding image 3 - Keys/moving into new home
  static const String onboarding3 =
      'https://images.unsplash.com/photo-1560518883-ce09059eeffa?w=800&q=80';

  /// List of all onboarding images
  static const List<String> onboardingImages = [
    onboarding1,
    onboarding2,
    onboarding3,
  ];

  // ============================================================
  // EMPTY STATE IMAGES (Placeholder URLs)
  // ============================================================

  /// No properties found
  static const String emptyProperties =
      'https://images.unsplash.com/photo-1560518883-ce09059eeffa?w=600&q=80';

  /// No favorites/saved items
  static const String emptyFavorites =
      'https://images.unsplash.com/photo-1516156008625-3a9d6067fab5?w=600&q=80';

  /// No messages/chat
  static const String emptyMessages =
      'https://images.unsplash.com/photo-1577563908411-5077b6dc7624?w=600&q=80';

  /// No notifications
  static const String emptyNotifications =
      'https://images.unsplash.com/photo-1512314889357-e157c22f938d?w=600&q=80';

  /// No search results
  static const String emptySearch =
      'https://images.unsplash.com/photo-1486312338219-ce68d2c6f44d?w=600&q=80';

  /// No roommates found
  static const String emptyRoommates =
      'https://images.unsplash.com/photo-1543269865-cbf427effbad?w=600&q=80';

  /// Error state
  static const String errorState =
      'https://images.unsplash.com/photo-1555861496-0666c8981751?w=600&q=80';

  /// No internet connection
  static const String noInternet =
      'https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?w=600&q=80';

  // ============================================================
  // PLACEHOLDER IMAGES (Fallback URLs)
  // ============================================================

  /// Property placeholder image
  static const String propertyPlaceholder =
      'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800&q=80';

  /// User avatar placeholder
  static const String avatarPlaceholder =
      'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200&q=80';

  /// Agent profile placeholder
  static const String agentPlaceholder =
      'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=400&q=80';

  /// Property interior placeholder
  static const String interiorPlaceholder =
      'https://images.unsplash.com/photo-1502672023488-70e25813eb80?w=800&q=80';

  /// Neighborhood/location placeholder
  static const String locationPlaceholder =
      'https://images.unsplash.com/photo-1449824913935-59a10b8d2000?w=800&q=80';

  // ============================================================
  // CATEGORY IMAGES (Placeholder URLs)
  // ============================================================

  /// Apartment category
  static const String categoryApartment =
      'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=600&q=80';

  /// House category
  static const String categoryHouse =
      'https://images.unsplash.com/photo-1568605114967-8130f3a36994?w=600&q=80';

  /// Duplex category
  static const String categoryDuplex =
      'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?w=600&q=80';

  /// Studio category
  static const String categoryStudio =
      'https://images.unsplash.com/photo-1536376072261-38c75010e6c9?w=600&q=80';

  /// Commercial category
  static const String categoryCommercial =
      'https://images.unsplash.com/photo-1497366216548-37526070297c?w=600&q=80';

  /// Land category
  static const String categoryLand =
      'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=600&q=80';

  // ============================================================
  // FEATURE IMAGES
  // ============================================================

  /// Verified badge/trust
  static const String verified =
      'https://images.unsplash.com/photo-1633265486064-086b219458ec?w=400&q=80';

  /// Virtual tour
  static const String virtualTour =
      'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=600&q=80';

  // ============================================================
  // HELPER METHODS
  // ============================================================

  /// Generate a picsum.photos placeholder with specific dimensions
  static String picsumPlaceholder({
    int width = 800,
    int height = 600,
    int? seed,
  }) {
    final seedParam = seed != null ? '?random=$seed' : '';
    return 'https://picsum.photos/$width/$height$seedParam';
  }

  /// Generate property image placeholder with index
  static String propertyImage(int index) {
    return 'https://picsum.photos/800/600?random=$index';
  }

  /// Generate avatar placeholder with seed
  static String avatar(String seed) {
    return 'https://api.dicebear.com/7.x/avataaars/png?seed=$seed';
  }
}