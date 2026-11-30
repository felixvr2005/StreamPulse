/// Severidad y Política de Actualización de Complementos
enum AddonUpdateSeverity {
  /// No hay actualización disponible o la versión candidata es igual/inferior.
  none,

  /// Actualización menor o de corrección sin nuevos permisos solicitados.
  /// Se descarga y aplica en segundo plano de manera 100% silenciosa.
  silent,

  /// Salto de versión mayor o escalada de permisos (solicita accesos no aprobados previamente).
  /// Requiere revisión y consentimiento explícito del usuario.
  critical,

  /// Manifiesto corrupto, incompatible con la plataforma o identificador inconsistente.
  incompatible,
}
