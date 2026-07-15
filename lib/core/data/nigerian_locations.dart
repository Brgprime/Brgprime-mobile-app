/// Locations ported from the web app (`src/data/nigerianLocations.js`).
class NigerianLocationsData {
  NigerianLocationsData._();

  /// Used by the Properties filter dropdown (cities + Lagos/Abuja areas).
  static const List<String> nigerianLocations = [
    'Lagos',
    'Abuja',
    'Port Harcourt',
    'Ibadan',
    'Enugu',
    'Benin City',
    'Kano',
    'Kaduna',
    'Asaba',
    'Owerri',
    'Uyo',
    'Calabar',
    'Jos',
    'Abeokuta',
    'Warri',
    'Lekki',
    'Victoria Island',
    'Ikoyi',
    'Yaba',
    'Ajah',
    'Maitama',
    'Wuse',
    'Gwarinpa',
    'Asokoro',
    'GRA',
  ];

  /// Dashboard "Popular Locations" carousel — city, listing count, image seed.
  static const List<Map<String, dynamic>> popularLocations = [
    {'name': 'Lagos', 'count': 1240, 'seed': 'Lagos'},
    {'name': 'Abuja', 'count': 860, 'seed': 'Abuja'},
    {'name': 'Port Harcourt', 'count': 412, 'seed': 'PortHarcourt'},
    {'name': 'Ibadan', 'count': 318, 'seed': 'Ibadan'},
    {'name': 'Enugu', 'count': 244, 'seed': 'Enugu'},
    {'name': 'Benin City', 'count': 196, 'seed': 'BeninCity'},
    {'name': 'Kano', 'count': 173, 'seed': 'Kano'},
    {'name': 'Kaduna', 'count': 151, 'seed': 'Kaduna'},
  ];

  static String locationImage(String seed) =>
      'https://picsum.photos/seed/$seed/300/200';
}
