enum SignalQualityTier {
  tier4K(priorityWeight: 100, displayName: '4K UHD'),
  tierFHD(priorityWeight: 80, displayName: 'Full HD'),
  tierHD(priorityWeight: 60, displayName: 'HD'),
  tierInternational(priorityWeight: 40, displayName: 'Internacional'),
  tierBackup(priorityWeight: 20, displayName: 'Respaldo');

  final int priorityWeight;
  final String displayName;

  const SignalQualityTier({
    required this.priorityWeight,
    required this.displayName,
  });

  static SignalQualityTier fromResolution({int? height, String? label}) {
    if (height != null) {
      if (height >= 2160) return SignalQualityTier.tier4K;
      if (height >= 1080) return SignalQualityTier.tierFHD;
      if (height >= 720) return SignalQualityTier.tierHD;
      return SignalQualityTier.tierBackup;
    }

    if (label != null) {
      final l = label.toLowerCase();
      if (l.contains('4k') || l.contains('2160') || l.contains('uhd')) {
        return SignalQualityTier.tier4K;
      }
      if (l.contains('international') || l.contains('intl') || l.contains('feed')) {
        return SignalQualityTier.tierInternational;
      }
      if (l.contains('1080') || l.contains('fhd') || l.contains('full hd')) {
        return SignalQualityTier.tierFHD;
      }
      if (l.contains('720') || l.contains('hd')) {
        return SignalQualityTier.tierHD;
      }
      if (l.contains('backup') || l.contains('sd') || l.contains('respaldo') || l.contains('espejo')) {
        return SignalQualityTier.tierBackup;
      }
    }

    return SignalQualityTier.tierHD;
  }
}
