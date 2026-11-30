/// Modos de superresolución y reescalado de video mediante IA y visión artificial local.
enum AiUpscalingMode {
  off(
    displayName: 'Desactivado',
    description: 'Escalado nativo estándar sin procesamiento por IA.',
    scaleFilter: 'bilinear',
    cscaleFilter: 'bilinear',
    isAiActive: false,
  ),
  balanced(
    displayName: 'FSR Equilibrado',
    description: 'Realce adaptativo de microcontraste y contornos (FidelityFX CAS).',
    scaleFilter: 'spline36',
    cscaleFilter: 'spline36',
    isAiActive: true,
  ),
  sharp(
    displayName: 'EWA Lanczos (Nitidez)',
    description: 'Reconstrucción subpíxel con kernel Jinc elíptico anti-aliasing.',
    scaleFilter: 'ewa_lanczossharp',
    cscaleFilter: 'ewa_lanczos',
    isAiActive: true,
  ),
  ultraAi(
    displayName: 'Ultra IA Neuronal',
    description: 'Superresolución profunda para SD/720p con Sigmoid curve y anti-ringing.',
    scaleFilter: 'ewa_lanczossharp',
    cscaleFilter: 'ewa_lanczos',
    isAiActive: true,
  );

  final String displayName;
  final String description;
  final String scaleFilter;
  final String cscaleFilter;
  final bool isAiActive;

  const AiUpscalingMode({
    required this.displayName,
    required this.description,
    required this.scaleFilter,
    required this.cscaleFilter,
    required this.isAiActive,
  });
}
