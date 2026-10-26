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
    this.accentColor = const Color(0xFFD97706),
  });

  final String id;
  final String titleTamil;
  final String titleEnglish;
  final String? gridTitleTamil;
  final String? gridTitleEnglish;
  final IconData icon;
  final String? routeId;
  final Color accentColor;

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

/// Canonical ALP home menu — premier working modules with precision jewel accents.
const List<HomeMenuItem> kAlpHomeMenuItems = <HomeMenuItem>[
  HomeMenuItem(
    id: 'horoscope',
    titleTamil: 'ஜாதகம் (ALP கணிதம்)',
    titleEnglish: 'ALP Calculation',
    gridTitleTamil: 'ஜாதகம்',
    gridTitleEnglish: 'ALP Calc',
    icon: Icons.auto_awesome,
    routeId: 'horoscope',
    accentColor: Color(0xFFD97706), // Surya Amber Gold
  ),
  HomeMenuItem(
    id: 'prasannam',
    titleTamil: 'பிரசன்னம்',
    titleEnglish: 'Horary Matrix',
    gridTitleTamil: 'பிரசன்னம்',
    gridTitleEnglish: 'Prasannam',
    icon: Icons.psychology,
    routeId: 'prasannam',
    accentColor: Color(0xFF059669), // Brihaspati Emerald Jade
  ),
  HomeMenuItem(
    id: 'panchangam',
    titleTamil: 'பஞ்சாங்கம்',
    titleEnglish: 'Vedic Ephemeris',
    gridTitleTamil: 'பஞ்சாங்கம்',
    gridTitleEnglish: 'Panchangam',
    icon: Icons.calendar_month,
    routeId: 'panchangam',
    accentColor: Color(0xFF0284C7), // Chandra Azure Blue
  ),
  HomeMenuItem(
    id: 'transit',
    titleTamil: 'கோச்சாரம்',
    titleEnglish: 'Transit Data',
    gridTitleTamil: 'கோச்சாரம்',
    gridTitleEnglish: 'Transit Data',
    icon: Icons.public,
    routeId: 'transit',
    accentColor: Color(0xFFE11D48), // Mangal Crimson Rose
  ),
  HomeMenuItem(
    id: 'clients',
    titleTamil: 'வாடிக்கையாளர்கள்',
    titleEnglish: 'Client Management',
    gridTitleTamil: 'வாடிக்கையாளர்',
    gridTitleEnglish: 'Clients',
    icon: Icons.people_outline,
    routeId: 'clients',
    accentColor: Color(0xFF6366F1), // Royal Indigo
  ),
  HomeMenuItem(
    id: 'about_method',
    titleTamil: 'நிறுவனர் மற்றும் முறை பற்றி',
    titleEnglish: 'About Founder & Method',
    gridTitleTamil: 'முறை பற்றி',
    gridTitleEnglish: 'About Method',
    icon: Icons.info_outline,
    routeId: 'about_method',
    accentColor: Color(0xFFB45309), // Ancient Vedic Bronze
  ),
  HomeMenuItem(
    id: 'training_videos',
    titleTamil: 'பயிற்சி பாடங்கள்',
    titleEnglish: 'Training Lessons',
    gridTitleTamil: 'பயிற்சி',
    gridTitleEnglish: 'Training',
    icon: Icons.play_lesson_rounded,
    routeId: 'training_videos',
    accentColor: Color(0xFF7C3AED), // Royal Vedic Amethyst
  ),
  HomeMenuItem(
    id: 'preferences',
    titleTamil: 'விருப்பத் தேர்வுகள்',
    titleEnglish: 'Preferences & Settings',
    gridTitleTamil: 'விருப்பங்கள்',
    gridTitleEnglish: 'Preferences',
    icon: Icons.tune,
    routeId: 'preferences',
    accentColor: Color(0xFF475569), // Executive Platinum Slate
  ),
  HomeMenuItem(
    id: 'purchase',
    titleTamil: 'பிரீமியம் சந்தா',
    titleEnglish: 'Pro Membership',
    gridTitleTamil: 'பிரீமியம்',
    gridTitleEnglish: 'Pro License',
    icon: Icons.verified,
    routeId: 'purchase',
    accentColor: Color(0xFFD4AF37), // Imperial Gold Crown
  ),
];


