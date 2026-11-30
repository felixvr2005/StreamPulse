enum IptvSourceType {
  m3u,
  xtreamCodes,
  stremioAddon,
  fastPluto,
}

class IptvSourceEntity {
  final String id;
  final String name;
  final String description;
  final String url;
  final IptvSourceType type;
  final String category;
  final bool isEnabled;
  final bool isCustom;
  final int channelCount;
  final String? iconUrl;

  const IptvSourceEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.url,
    this.type = IptvSourceType.m3u,
    this.category = 'General',
    this.isEnabled = true,
    this.isCustom = false,
    this.channelCount = 0,
    this.iconUrl,
  });

  IptvSourceEntity copyWith({
    String? id,
    String? name,
    String? description,
    String? url,
    IptvSourceType? type,
    String? category,
    bool? isEnabled,
    bool? isCustom,
    int? channelCount,
    String? iconUrl,
  }) {
    return IptvSourceEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      url: url ?? this.url,
      type: type ?? this.type,
      category: category ?? this.category,
      isEnabled: isEnabled ?? this.isEnabled,
      isCustom: isCustom ?? this.isCustom,
      channelCount: channelCount ?? this.channelCount,
      iconUrl: iconUrl ?? this.iconUrl,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'url': url,
        'type': type.name,
        'category': category,
        'isEnabled': isEnabled,
        'isCustom': isCustom,
        'channelCount': channelCount,
        'iconUrl': iconUrl,
      };

  factory IptvSourceEntity.fromJson(Map<String, dynamic> json) =>
      IptvSourceEntity(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        url: json['url'] as String,
        type: IptvSourceType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => IptvSourceType.m3u,
        ),
        category: json['category'] as String? ?? 'General',
        isEnabled: json['isEnabled'] as bool? ?? true,
        isCustom: json['isCustom'] as bool? ?? false,
        channelCount: json['channelCount'] as int? ?? 0,
        iconUrl: json['iconUrl'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IptvSourceEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          url == other.url &&
          isEnabled == other.isEnabled;

  @override
  int get hashCode => Object.hash(id, url, isEnabled);
}
