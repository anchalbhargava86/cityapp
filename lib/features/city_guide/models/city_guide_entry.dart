import 'package:cloud_firestore/cloud_firestore.dart';

enum GuideCategory {
  monument,
  temple,
  restaurant,
  streetFood,
  hotel,
  market,
  hospital,
  atm,
  petrolPump,
}

class CityGuideEntry {
  final String id;
  final String name;
  final String nameHindi;
  final GuideCategory category;
  final String description;
  final String descriptionHindi;
  final String locality;
  final double? lat;
  final double? lng;
  final String? phone;
  final String? timings;
  final String? entryFee;       // For monuments
  final String? priceRange;     // For restaurants: ₹, ₹₹, ₹₹₹
  final String? specialty;      // "Best for: Petha, Biryani..."
  final List<String> photoUrls;
  final List<String> tips;      // Local insider tips
  final double rating;
  final int reviewCount;
  final bool isOfflineCached;   // Pre-loaded for tourists with no connectivity

  const CityGuideEntry({
    required this.id,
    required this.name,
    required this.nameHindi,
    required this.category,
    required this.description,
    required this.descriptionHindi,
    required this.locality,
    this.lat,
    this.lng,
    this.phone,
    this.timings,
    this.entryFee,
    this.priceRange,
    this.specialty,
    this.photoUrls = const [],
    this.tips = const [],
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isOfflineCached = false,
  });

  factory CityGuideEntry.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CityGuideEntry(
      id: doc.id,
      name: d['name'] ?? '',
      nameHindi: d['nameHindi'] ?? '',
      category: GuideCategory.values.byName(d['category'] ?? 'monument'),
      description: d['description'] ?? '',
      descriptionHindi: d['descriptionHindi'] ?? '',
      locality: d['locality'] ?? '',
      lat: (d['lat'] as num?)?.toDouble(),
      lng: (d['lng'] as num?)?.toDouble(),
      phone: d['phone'],
      timings: d['timings'],
      entryFee: d['entryFee'],
      priceRange: d['priceRange'],
      specialty: d['specialty'],
      photoUrls: List<String>.from(d['photoUrls'] ?? []),
      tips: List<String>.from(d['tips'] ?? []),
      rating: (d['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: d['reviewCount'] ?? 0,
      isOfflineCached: d['isOfflineCached'] ?? false,
    );
  }

  // Seeded Agra data for launch — pre-populate Firestore with these
  static List<Map<String, dynamic>> get seedData => [
    {
      'name': 'Taj Mahal', 'nameHindi': 'ताज महल',
      'category': 'monument',
      'description': 'UNESCO World Heritage Site. One of the Seven Wonders of the World. Built by Mughal Emperor Shah Jahan in memory of his wife Mumtaz Mahal.',
      'descriptionHindi': 'यूनेस्को विश्व धरोहर स्थल। दुनिया के सात अजूबों में से एक।',
      'locality': 'Taj Ganj',
      'lat': 27.1751, 'lng': 78.0421,
      'timings': 'Sunrise to Sunset (Closed on Fridays)',
      'entryFee': '₹50 (Indian) · ₹1300 (Foreign)',
      'tips': ['Visit at sunrise for best light and smaller crowds', 'Buy tickets online to skip queues', 'Friday is closed for prayers', 'No food or tobacco inside'],
      'photoUrls': [], 'rating': 5.0, 'reviewCount': 10000, 'isOfflineCached': true,
    },
    {
      'name': 'Agra Fort', 'nameHindi': 'आगरा किला',
      'category': 'monument',
      'description': 'A UNESCO World Heritage Site and massive 16th-century Mughal fort. Shah Jahan was imprisoned here by his son Aurangzeb.',
      'descriptionHindi': '16वीं सदी का भव्य मुगल किला। यूनेस्को विश्व धरोहर।',
      'locality': 'Agra Fort',
      'lat': 27.1795, 'lng': 78.0211,
      'timings': '6:00 AM – 6:00 PM (Daily)',
      'entryFee': '₹40 (Indian) · ₹600 (Foreign)',
      'tips': ['Combine with Taj Mahal same day', 'Evening light is beautiful on the red sandstone', 'Takes 2-3 hours to see properly'],
      'photoUrls': [], 'rating': 4.7, 'reviewCount': 5000, 'isOfflineCached': true,
    },
    {
      'name': 'Fatehpur Sikri', 'nameHindi': 'फतेहपुर सीकरी',
      'category': 'monument',
      'description': 'A magnificent abandoned Mughal city built by Emperor Akbar. Remarkably well-preserved.',
      'descriptionHindi': 'अकबर द्वारा निर्मित भव्य मुगल नगर।',
      'locality': 'Fatehpur Sikri',
      'lat': 27.0945, 'lng': 77.6591,
      'timings': 'Sunrise to Sunset',
      'entryFee': '₹40 (Indian) · ₹610 (Foreign)',
      'tips': ['40km from Agra — hire a day-trip taxi', 'Morning visit avoids afternoon heat', 'Auto-rickshaws from parking to gate available'],
      'photoUrls': [], 'rating': 4.6, 'reviewCount': 3000, 'isOfflineCached': true,
    },
    {
      'name': 'Peshawri — ITC Mughal', 'nameHindi': 'पेशावरी',
      'category': 'restaurant',
      'description': 'Legendary North-West Frontier cuisine. Dal Bukhara and Burra Kebab are unmissable.',
      'descriptionHindi': 'उत्तर-पश्चिम सीमांत व्यंजन। दाल बुखारा प्रसिद्ध है।',
      'locality': 'Fatehabad Road',
      'timings': '12:30 PM – 3:00 PM, 7:30 PM – 11:45 PM',
      'priceRange': '₹₹₹',
      'specialty': 'Dal Bukhara, Burra Kebab, Seekh Kebab',
      'tips': ['Reservation recommended on weekends', 'Lunch is less crowded than dinner'],
      'photoUrls': [], 'rating': 4.8, 'reviewCount': 800, 'isOfflineCached': true,
    },
    {
      'name': 'Deviram Sweets', 'nameHindi': 'देवीराम मिठाई',
      'category': 'streetFood',
      'description': 'Agra\'s most famous shop for authentic Petha — the city\'s signature sweet. Multiple varieties.',
      'descriptionHindi': 'आगरा के प्रसिद्ध पेठे की दुकान।',
      'locality': 'Noori Gate',
      'timings': '8:00 AM – 10:00 PM',
      'priceRange': '₹',
      'specialty': 'Angoori Petha, Plain Petha, Kesar Petha',
      'tips': ['Buy vacuum-packed for taking home', 'Avoid buying from roadside vendors near Taj — overpriced'],
      'photoUrls': [], 'rating': 4.5, 'reviewCount': 1200, 'isOfflineCached': true,
    },
    {
      'name': 'Sadar Bazaar', 'nameHindi': 'सदर बाजार',
      'category': 'market',
      'description': 'Main shopping market for leather goods, marble inlay work, and local handicrafts.',
      'descriptionHindi': 'चमड़े का सामान और संगमरमर की कारीगरी के लिए प्रसिद्ध।',
      'locality': 'Sadar',
      'timings': '10:00 AM – 8:00 PM (Closed Sunday)',
      'tips': ['Bargain — first price is always inflated', 'Marble items are genuine local craft', 'Check hallmark on leather goods'],
      'photoUrls': [], 'rating': 4.1, 'reviewCount': 500, 'isOfflineCached': true,
    },
  ];
}
