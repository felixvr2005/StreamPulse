enum DaznEventStatus {
  live('En Directo'),
  upcoming('Próximamente'),
  onDemand('Bajo Demanda');

  final String label;
  const DaznEventStatus(this.label);

  bool get isLive => this == DaznEventStatus.live;
  bool get isUpcoming => this == DaznEventStatus.upcoming;
  bool get isOnDemand => this == DaznEventStatus.onDemand;
}
