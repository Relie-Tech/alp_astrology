import 'package:flutter/material.dart';

/// A single home screen menu entry.
class HomeMenuItem {
  const HomeMenuItem({
    required this.id,
    required this.titleTamil,
    required this.titleEnglish,
    required this.icon,
    this.gridTitleTamil,
    this.gridTitleEnglish,
    this.routeId,
  });

  final String id;
  final String titleTamil;
  final String titleEnglish;
  final String? gridTitleTamil;
  final String? gridTitleEnglish;
  final IconData icon;
  final String? routeId;

  String titleFor(String languageCode) {
    return languageCode == 'en' ? titleEnglish : titleTamil;
  }

  String gridTitleFor(String languageCode) {
    if (languageCode == 'en') {
      return gridTitleEnglish ?? titleEnglish;
    }
    return gridTitleTamil ?? titleTamil;
  }
}

/// Canonical ALP home menu — order must not change.
const List<HomeMenuItem> kAlpHomeMenuItems = <HomeMenuItem>[
  HomeMenuItem(
    id: 'horoscope',
    titleTamil: 'ஜாதகம்',
    titleEnglish: 'ALP Calculation',
    gridTitleTamil: 'ஜாதகம்',
    gridTitleEnglish: 'ALP Calc',
    icon: Icons.auto_awesome,
    routeId: 'horoscope',
  ),
  HomeMenuItem(
    id: 'alp_marriage',
    titleTamil: 'ALP திருமண பொருத்தம்',
    titleEnglish: 'ALP Match Matrix',
    gridTitleTamil: 'ALP திருமண பொருத்தம்',
    gridTitleEnglish: 'ALP Match',
    icon: Icons.favorite,
  ),
  HomeMenuItem(
    id: 'panchangam',
    titleTamil: 'பஞ்சாங்கம்',
    titleEnglish: 'Vedic Ephemeris',
    gridTitleTamil: 'பஞ்சாங்கம்',
    gridTitleEnglish: 'Panchangam',
    icon: Icons.calendar_month,
    routeId: 'panchangam',
  ),
  HomeMenuItem(
    id: 'prasannam',
    titleTamil: 'பிரசன்னம்',
    titleEnglish: 'Horary Matrix',
    gridTitleTamil: 'பிரசன்னம்',
    gridTitleEnglish: 'Prasannam',
    icon: Icons.psychology,
    routeId: 'prasannam',
  ),
  HomeMenuItem(
    id: 'marriage_match',
    titleTamil: 'திருமண பொருத்தம்',
    titleEnglish: 'Synastry Analysis',
    gridTitleTamil: 'திருமண பொருத்தம்',
    gridTitleEnglish: 'Synastry Match',
    icon: Icons.people,
  ),
  HomeMenuItem(
    id: 'purchase',
    titleTamil: 'கொள்முதல்',
    titleEnglish: 'Purchase',
    icon: Icons.shopping_bag,
    routeId: 'purchase',
  ),
  HomeMenuItem(
    id: 'preferences',
    titleTamil: 'விருப்பத் தேர்வுகள்',
    titleEnglish: 'Preferences',
    gridTitleTamil: 'விருப்பத் தேர்வுகள்',
    gridTitleEnglish: 'Preferences',
    icon: Icons.tune,
    routeId: 'preferences',
  ),
  HomeMenuItem(
    id: 'about_method',
    titleTamil: 'நிறுவனர் மற்றும் முறை பற்றி',
    titleEnglish: 'About Founder & Method',
    gridTitleTamil: 'முறை பற்றி',
    gridTitleEnglish: 'About Method',
    icon: Icons.info,
    routeId: 'about_method',
  ),
  HomeMenuItem(
    id: 'youtube',
    titleTamil: 'யூடியூப் வீடியோ',
    titleEnglish: 'YouTube Videos',
    gridTitleTamil: 'யூடியூப் வீடியோ',
    gridTitleEnglish: 'YouTube Videos',
    icon: Icons.play_circle,
  ),
  HomeMenuItem(
    id: 'stock_market',
    titleTamil: 'பங்கு சந்தை',
    titleEnglish: 'Stock Market',
    icon: Icons.trending_up,
  ),
  HomeMenuItem(
    id: 'training',
    titleTamil: 'பயிற்சி பாடங்கள்',
    titleEnglish: 'Training Courses',
    gridTitleTamil: 'பயிற்சி',
    gridTitleEnglish: 'Training',
    icon: Icons.school,
  ),
  HomeMenuItem(
    id: 'transit',
    titleTamil: 'Transit Data',
    titleEnglish: 'Transit Data',
    gridTitleTamil: 'Transit Data',
    gridTitleEnglish: 'Transit Data',
    icon: Icons.public,
    routeId: 'transit',
  ),
  HomeMenuItem(
    id: 'numerology',
    titleTamil: 'எண் கணிதம்',
    titleEnglish: 'Numerology',
    gridTitleTamil: 'எண் கணிதம்',
    gridTitleEnglish: 'Numerology',
    icon: Icons.pin,
  ),
  HomeMenuItem(
    id: 'articles',
    titleTamil: 'ALP ARTICLES BY MASTER',
    titleEnglish: 'ALP Articles by Master',
    gridTitleTamil: 'ALP கட்டுரைகள்',
    gridTitleEnglish: 'ALP Articles',
    icon: Icons.article,
  ),
];
