import '../../../domain/entities/channel_entity.dart';

abstract class IptvLocalDataSource {
  Future<List<ChannelEntity>> getCachedChannels(String sourceUrl);
  Future<void> saveChannels(List<ChannelEntity> channels, String sourceUrl);
  Future<void> clearChannels(String sourceUrl);
}
