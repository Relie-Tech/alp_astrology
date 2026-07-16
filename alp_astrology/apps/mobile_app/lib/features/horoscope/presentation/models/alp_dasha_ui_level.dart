import 'package:alp_engine/alp_engine.dart';

/// Display labels for [AlpDashaLevel] in the ALP dasha hierarchy UI.
extension AlpDashaLevelUi on AlpDashaLevel {
  String chipLabel(bool useTamil) {
    if (useTamil) {
      return switch (this) {
        AlpDashaLevel.pada => 'பா',
        AlpDashaLevel.bhukti => 'பு',
        AlpDashaLevel.antaram => 'அம்',
        AlpDashaLevel.sookshmam => 'சூ',
        AlpDashaLevel.pranam => 'ப்ர',
        AlpDashaLevel.deham => 'தே',
      };
    }
    return switch (this) {
      AlpDashaLevel.pada => 'PA',
      AlpDashaLevel.bhukti => 'BH',
      AlpDashaLevel.antaram => 'AN',
      AlpDashaLevel.sookshmam => 'SK',
      AlpDashaLevel.pranam => 'PR',
      AlpDashaLevel.deham => 'DH',
    };
  }

  String levelTitle(bool useTamil) {
    if (useTamil) {
      return switch (this) {
        AlpDashaLevel.pada => 'ALP தசை (பாதம்)',
        AlpDashaLevel.bhukti => 'ALP புக்தி',
        AlpDashaLevel.antaram => 'ALP அந்தரம்',
        AlpDashaLevel.sookshmam => 'ALP சூக்ஷ்மம்',
        AlpDashaLevel.pranam => 'ALP பிராணம்',
        AlpDashaLevel.deham => 'ALP தேகம்',
      };
    }
    return switch (this) {
      AlpDashaLevel.pada => 'ALP Dasha (Pada)',
      AlpDashaLevel.bhukti => 'ALP Bhukti',
      AlpDashaLevel.antaram => 'ALP Antaram',
      AlpDashaLevel.sookshmam => 'ALP Sookshmam',
      AlpDashaLevel.pranam => 'ALP Pranam',
      AlpDashaLevel.deham => 'ALP Deham',
    };
  }

  int get uiDepth => depth - 1;
}
