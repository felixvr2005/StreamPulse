/// Formato de alto rango dinámico (HDR) y perfil de color detectado en el flujo de vídeo.
enum HdrFormat {
  sdr('SDR (BT.709)', false),
  hdr10('HDR10 Estático (BT.2020)', true),
  hdr10Plus('HDR10+ Dinámico (Peak Compute)', true),
  dolbyVisionProfile7('Dolby Vision Perfil 7 (Dual Layer/MEL/FEL)', true),
  dolbyVisionProfile8('Dolby Vision Perfil 8 (Single Track/RPU)', true),
  hlg('HLG (Hybrid Log-Gamma)', true),
  unknown('Desconocido / Auto', false);

  final String label;
  final bool isHdr;

  const HdrFormat(this.label, this.isHdr);
}
