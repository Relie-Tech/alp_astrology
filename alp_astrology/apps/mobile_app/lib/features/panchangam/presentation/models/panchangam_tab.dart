/// Panchangam screen tab identifiers.
enum PanchangamTab {
  panchangam,
  kundali,
  hora,
  panchaPakshi,
  panchaboodhaThatuvam,
  mukkunaVelai,
}

extension PanchangamTabLabels on PanchangamTab {
  String label({required bool isEnglish}) {
    switch (this) {
      case PanchangamTab.panchangam:
        return isEnglish ? 'Panchangam' : 'பஞ்சாங்கம்';
      case PanchangamTab.kundali:
        return isEnglish ? 'Kundali' : 'குண்டலி';
      case PanchangamTab.hora:
        return isEnglish ? 'Hora' : 'ஹோரை';
      case PanchangamTab.panchaPakshi:
        return isEnglish ? 'Pancha Pakshi' : 'பஞ்ச பட்சி';
      case PanchangamTab.panchaboodhaThatuvam:
        return isEnglish ? 'Panchaboodha' : 'பஞ்ச பூதம்';
      case PanchangamTab.mukkunaVelai:
        return isEnglish ? 'Mukkuna Velai' : 'முக்குண வேலை';
    }
  }
}
