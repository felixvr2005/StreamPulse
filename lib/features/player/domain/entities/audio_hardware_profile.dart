/// Perfiles de hardware de audio para optimización de salida y sincronización labial.
enum AudioHardwareProfile {
  stereo(
    label: 'Stereo',
    description: 'Altavoces integrados o auriculares estéreo 2.0',
    mpvChannels: 'stereo',
    spdifCodecs: 'no',
    defaultDelayMs: 0.0,
  ),
  soundbarArc(
    label: 'Barra ARC',
    description: 'Barra de sonido HDMI ARC/eARC con compensación de latencia',
    mpvChannels: 'stereo',
    spdifCodecs: 'no',
    defaultDelayMs: -40.0,
  ),
  surround51(
    label: 'Surround 5.1',
    description: 'Receptor AV o Home Theater 5.1 (PCM multicanal)',
    mpvChannels: '5.1',
    spdifCodecs: 'no',
    defaultDelayMs: 0.0,
  ),
  surround71(
    label: 'Surround 7.1',
    description: 'Sistema envolvente 7.1 o Dolby Atmos multicanal',
    mpvChannels: '7.1',
    spdifCodecs: 'no',
    defaultDelayMs: 0.0,
  ),
  passthroughBitstream(
    label: 'Passthrough',
    description: 'Transmisión directa bitstream (AC3, E-AC3, DTS-HD, TrueHD)',
    mpvChannels: 'auto',
    spdifCodecs: 'ac3,eac3,dts-hd,truehd',
    defaultDelayMs: 0.0,
  );

  final String label;
  final String description;
  final String mpvChannels;
  final String spdifCodecs;
  final double defaultDelayMs;

  const AudioHardwareProfile({
    required this.label,
    required this.description,
    required this.mpvChannels,
    required this.spdifCodecs,
    required this.defaultDelayMs,
  });
}
