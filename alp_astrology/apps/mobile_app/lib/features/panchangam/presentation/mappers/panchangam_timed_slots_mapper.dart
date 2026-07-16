/// Tamil / English labels for Mukkuna Velai and Panchabhoota rows.
abstract final class PanchangamTimedSlotsMapper {
  static String mukkunaGuna(String key, {required bool isEnglish}) {
    if (isEnglish) {
      switch (key) {
        case 'sathvikam':
          return 'Sathvikam';
        case 'rakshasam':
          return 'Rakshasam';
        case 'thamasam':
          return 'Thamasam';
        default:
          return key;
      }
    }

    switch (key) {
      case 'sathvikam':
        return 'சாத்வீகம்';
      case 'rakshasam':
        return 'ராக்ஷஸம்';
      case 'thamasam':
        return 'தாமஸம்';
      default:
        return key;
    }
  }

  static String panchabhootaElement(String key, {required bool isEnglish}) {
    if (isEnglish) {
      switch (key) {
        case 'ether_male':
          return 'Ether[M]';
        case 'earth_male':
          return 'Earth[M]';
        case 'water_female':
          return 'Water[F]';
        case 'fire':
          return 'Fire';
        case 'air':
          return 'Air';
        default:
          return key;
      }
    }

    switch (key) {
      case 'ether_male':
        return 'ஆகாசம்[M]';
      case 'earth_male':
        return 'பூமி[M]';
      case 'water_female':
        return 'நீர்[F]';
      case 'fire':
        return 'நெருப்பு';
      case 'air':
        return 'காற்று';
      default:
        return key;
    }
  }
}
