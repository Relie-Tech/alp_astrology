import 'package:flutter/foundation.dart';
import '../../presentation/models/chart_data.dart';

/// The 4 Vedic Gochara Murthi Nirnaya classifications based on Moon transit from Janma Rasi.
enum MurthiNirnaya {
  swarna,
  rajatha,
  thamra,
  loha;

  String label({required bool isEnglish}) {
    if (isEnglish) {
      switch (this) {
        case MurthiNirnaya.swarna:
          return 'Swarna - Gold';
        case MurthiNirnaya.rajatha:
          return 'Rajatha - Silver';
        case MurthiNirnaya.thamra:
          return 'Thamra - Copper';
        case MurthiNirnaya.loha:
          return 'Loha - Iron';
      }
    } else {
      switch (this) {
        case MurthiNirnaya.swarna:
          return 'பொன் - Swarna';
        case MurthiNirnaya.rajatha:
          return 'வெள்ளி - Silver';
        case MurthiNirnaya.thamra:
          return 'செம்பு - Copper';
        case MurthiNirnaya.loha:
          return 'இரும்பு - Iron';
      }
    }
  }

  bool get isBenefic =>
      this == MurthiNirnaya.swarna || this == MurthiNirnaya.rajatha;
}

/// The 9 Vedic Tara Balam classifications (Navatara Chakra).
enum TaraBalam {
  janma,
  sampat,
  vipat,
  kshema,
  pratyari,
  sadhaka,
  vadha,
  mitra,
  atiMitra;

  String label({required bool isEnglish}) {
    if (isEnglish) {
      switch (this) {
        case TaraBalam.janma:
          return 'Janma';
        case TaraBalam.sampat:
          return 'Sampat';
        case TaraBalam.vipat:
          return 'Vipat';
        case TaraBalam.kshema:
          return 'Kshema';
        case TaraBalam.pratyari:
          return 'Pratyari';
        case TaraBalam.sadhaka:
          return 'Sadhaka';
        case TaraBalam.vadha:
          return 'Vadha';
        case TaraBalam.mitra:
          return 'Mitra';
        case TaraBalam.atiMitra:
          return 'Ati Mitra';
      }
    } else {
      switch (this) {
        case TaraBalam.janma:
          return 'ஜென்மம்';
        case TaraBalam.sampat:
          return 'சம்பத்து';
        case TaraBalam.vipat:
          return 'ஆபத்து';
        case TaraBalam.kshema:
          return 'சேமம்';
        case TaraBalam.pratyari:
          return 'பிரத்யரி';
        case TaraBalam.sadhaka:
          return 'சாதகம்';
        case TaraBalam.vadha:
          return 'வதை';
        case TaraBalam.mitra:
          return 'மித்ரம்';
        case TaraBalam.atiMitra:
          return 'அதி மித்ரம்';
      }
    }
  }

  /// Whether this tara is generally auspicious.
  bool get isAuspicious {
    switch (this) {
      case TaraBalam.sampat:
      case TaraBalam.kshema:
      case TaraBalam.sadhaka:
      case TaraBalam.mitra:
      case TaraBalam.atiMitra:
        return true;
      case TaraBalam.janma:
      case TaraBalam.vipat:
      case TaraBalam.pratyari:
      case TaraBalam.vadha:
        return false;
    }
  }
}

/// Analysis metrics for an individual planet in Gocharam (Transit).
@immutable
class GocharaPlanetAnalysis {
  const GocharaPlanetAnalysis({
    required this.name,
    required this.tamilName,
    this.natalLongitude,
    required this.natalRasiName,
    required this.natalNakshatra,
    required this.natalPada,
    required this.transitLongitude,
    required this.transitRasiName,
    required this.transitNakshatra,
    required this.transitPada,
    required this.starFromBirthStar,
    required this.tara,
    required this.murthi,
    this.vedha = '-',
    this.vipareetaVedha = '-',
    this.hasLatta = false,
    this.isRetrograde = false,
    this.isCombust = false,
  });

  final String name;
  final String tamilName;
  final double? natalLongitude;
  final String natalRasiName;
  final String natalNakshatra;
  final int natalPada;

  final double transitLongitude;
  final String transitRasiName;
  final String transitNakshatra;
  final int transitPada;

  final int starFromBirthStar;
  final TaraBalam tara;
  final MurthiNirnaya murthi;
  final String vedha;
  final String vipareetaVedha;
  final bool hasLatta;
  final bool isRetrograde;
  final bool isCombust;
}

/// Complete Gocharam (Transit) analytical package for the horoscope.
@immutable
class GocharaAnalysis {
  const GocharaAnalysis({
    required this.eventMoment,
    required this.alpLordPath,
    required this.dashaLordPath,
    this.natalLagnamLongitude,
    required this.natalLagnamRasi,
    required this.natalLagnamNakshatra,
    required this.natalLagnamPada,
    required this.transitLagnamLongitude,
    required this.transitLagnamRasi,
    required this.transitLagnamNakshatra,
    required this.transitLagnamPada,
    required this.planets,
    required this.dualChartData,
  });

  final DateTime eventMoment;
  final String alpLordPath;
  final String dashaLordPath;

  final double? natalLagnamLongitude;
  final String natalLagnamRasi;
  final String natalLagnamNakshatra;
  final int natalLagnamPada;

  final double transitLagnamLongitude;
  final String transitLagnamRasi;
  final String transitLagnamNakshatra;
  final int transitLagnamPada;

  final List<GocharaPlanetAnalysis> planets;
  final ChartData dualChartData;
}
