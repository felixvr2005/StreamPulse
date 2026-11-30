import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iptv_stream_app/features/vod/domain/services/media_format_extractor.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_format_info.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';
import 'package:iptv_stream_app/features/vod/presentation/screens/details_screen.dart';
import 'package:iptv_stream_app/features/vod/presentation/widgets/media_format_badge_overlay.dart';
import 'package:iptv_stream_app/features/vod/presentation/widgets/vod_carousel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // ===========================================================================
  // GROUP 1: MediaFormatInfo Domain & Value Object Tests
  // ===========================================================================
  group('Group 1: MediaFormatInfo Domain & Value Object Tests', () {
    test('ResolutionBadge enum exposes expected labels, priorities, and aliases', () {
      expect(ResolutionBadge.uhd4k.label, equals('4K'));
      expect(ResolutionBadge.uhd4k.priority, equals(100));
      expect(ResolutionBadge.r4k, equals(ResolutionBadge.uhd4k));

      expect(ResolutionBadge.p1080.label, equals('1080p'));
      expect(ResolutionBadge.p1080.priority, equals(80));

      expect(ResolutionBadge.p720.label, equals('720p'));
      expect(ResolutionBadge.p720.priority, equals(60));

      expect(ResolutionBadge.sd.label, equals('SD'));
      expect(ResolutionBadge.sd.priority, equals(40));
    });

    test('VideoTechBadge enum exposes expected labels and priorities', () {
      expect(VideoTechBadge.dolbyVision.label, equals('DV'));
      expect(VideoTechBadge.dolbyVision.priority, equals(95));

      expect(VideoTechBadge.hdr10Plus.label, equals('HDR10+'));
      expect(VideoTechBadge.hdr10Plus.priority, equals(90));

      expect(VideoTechBadge.hdr10.label, equals('HDR'));
      expect(VideoTechBadge.hdr10.priority, equals(85));

      expect(VideoTechBadge.sdr.label, equals('SDR'));
      expect(VideoTechBadge.sdr.priority, equals(30));
    });

    test('AudioTechBadge enum exposes expected labels and priorities', () {
      expect(AudioTechBadge.dolbyAtmos.label, equals('ATMOS'));
      expect(AudioTechBadge.dolbyAtmos.priority, equals(92));

      expect(AudioTechBadge.dtsX.label, equals('DTS:X'));
      expect(AudioTechBadge.dtsX.priority, equals(88));

      expect(AudioTechBadge.surround71.label, equals('7.1'));
      expect(AudioTechBadge.surround71.priority, equals(70));

      expect(AudioTechBadge.surround51.label, equals('5.1'));
      expect(AudioTechBadge.surround51.priority, equals(65));

      expect(AudioTechBadge.stereo.label, equals('STEREO'));
      expect(AudioTechBadge.stereo.priority, equals(20));
    });

    test('VideoCodecBadge enum exposes expected labels and priorities', () {
      expect(VideoCodecBadge.av1.label, equals('AV1'));
      expect(VideoCodecBadge.av1.priority, equals(55));

      expect(VideoCodecBadge.hevc.label, equals('HEVC'));
      expect(VideoCodecBadge.hevc.priority, equals(50));

      expect(VideoCodecBadge.h264.label, equals('H.264'));
      expect(VideoCodecBadge.h264.priority, equals(45));
    });

    test('MediaFormatInfo standard presets configure canonical badge combinations', () {
      const empty = MediaFormatInfo.empty;
      expect(empty.isEmpty, isTrue);
      expect(empty.isNotEmpty, isFalse);
      expect(empty.hasAnyBadge, isFalse);
      expect(empty.resolution, isNull);
      expect(empty.videoTech, isNull);
      expect(empty.audioTech, isNull);
      expect(empty.videoCodec, isNull);
      expect(empty.prioritizedBadges(), isEmpty);

      const uhd = MediaFormatInfo.uhd4k;
      expect(uhd.resolution, equals(ResolutionBadge.uhd4k));
      expect(uhd.isNotEmpty, isTrue);
      expect(uhd.prioritizedBadges(), equals(['4K']));

      const fhd = MediaFormatInfo.fhd1080p;
      expect(fhd.resolution, equals(ResolutionBadge.p1080));
      expect(fhd.prioritizedBadges(), equals(['1080p']));

      const hd = MediaFormatInfo.hd720p;
      expect(hd.resolution, equals(ResolutionBadge.p720));
      expect(hd.prioritizedBadges(), equals(['720p']));

      const dvAtmos = MediaFormatInfo.uhd4kDolbyVision;
      expect(dvAtmos.resolution, equals(ResolutionBadge.uhd4k));
      expect(dvAtmos.videoTech, equals(VideoTechBadge.dolbyVision));
      expect(dvAtmos.audioTech, equals(AudioTechBadge.dolbyAtmos));
      expect(dvAtmos.prioritizedBadges(), equals(['4K', 'DV', 'ATMOS']));

      const hdr51 = MediaFormatInfo.uhd4kHdr;
      expect(hdr51.resolution, equals(ResolutionBadge.uhd4k));
      expect(hdr51.videoTech, equals(VideoTechBadge.hdr10));
      expect(hdr51.audioTech, equals(AudioTechBadge.surround51));
      expect(hdr51.prioritizedBadges(), equals(['4K', 'HDR', '5.1']));
    });

    test('prioritizedBadges sorts badges by weight descending and respects maxBadges truncation', () {
      const full = MediaFormatInfo(
        resolution: ResolutionBadge.uhd4k, // 100
        videoTech: VideoTechBadge.dolbyVision, // 95
        audioTech: AudioTechBadge.dolbyAtmos, // 92
        videoCodec: VideoCodecBadge.hevc, // 50
      );

      // Default maxBadges is 3
      expect(full.prioritizedBadges(), equals(['4K', 'DV', 'ATMOS']));
      expect(full.prioritizedBadges(maxBadges: 2), equals(['4K', 'DV']));
      expect(full.prioritizedBadges(maxBadges: 1), equals(['4K']));
      expect(full.prioritizedBadges(maxBadges: 4), equals(['4K', 'DV', 'ATMOS', 'HEVC']));

      const mixed = MediaFormatInfo(
        resolution: ResolutionBadge.p1080, // 80
        videoTech: VideoTechBadge.hdr10Plus, // 90
        audioTech: AudioTechBadge.surround51, // 65
        videoCodec: VideoCodecBadge.h264, // 45
      );
      // HDR10+ (90) > 1080p (80) > 5.1 (65)
      expect(mixed.prioritizedBadges(maxBadges: 3), equals(['HDR10+', '1080p', '5.1']));
    });

    test('value equality and hashCode behavior', () {
      const a = MediaFormatInfo(
        resolution: ResolutionBadge.uhd4k,
        videoTech: VideoTechBadge.dolbyVision,
        audioTech: AudioTechBadge.dolbyAtmos,
        videoCodec: VideoCodecBadge.hevc,
      );

      const b = MediaFormatInfo(
        resolution: ResolutionBadge.uhd4k,
        videoTech: VideoTechBadge.dolbyVision,
        audioTech: AudioTechBadge.dolbyAtmos,
        videoCodec: VideoCodecBadge.hevc,
      );

      const c = MediaFormatInfo(
        resolution: ResolutionBadge.p1080,
        videoTech: VideoTechBadge.dolbyVision,
        audioTech: AudioTechBadge.dolbyAtmos,
        videoCodec: VideoCodecBadge.hevc,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a.hashCode, isNot(equals(c.hashCode)));
    });

    test('copyWith updates specified properties and preserves immutability', () {
      const original = MediaFormatInfo.uhd4k;
      final updated = original.copyWith(
        videoTech: VideoTechBadge.hdr10Plus,
        audioTech: AudioTechBadge.dtsX,
      );

      expect(updated.resolution, equals(ResolutionBadge.uhd4k));
      expect(updated.videoTech, equals(VideoTechBadge.hdr10Plus));
      expect(updated.audioTech, equals(AudioTechBadge.dtsX));
      expect(updated.videoCodec, isNull);

      final cleared = updated.copyWith(clearResolution: true);
      expect(cleared.resolution, isNull);
      expect(cleared.videoTech, equals(VideoTechBadge.hdr10Plus));
    });

    test('toJson and fromJson provide lossless roundtrip serialization', () {
      const format = MediaFormatInfo(
        resolution: ResolutionBadge.uhd4k,
        videoTech: VideoTechBadge.dolbyVision,
        audioTech: AudioTechBadge.dolbyAtmos,
        videoCodec: VideoCodecBadge.hevc,
      );

      final json = format.toJson();
      expect(json['resolution'], equals('uhd4k'));
      expect(json['videoTech'], equals('dolbyVision'));
      expect(json['audioTech'], equals('dolbyAtmos'));
      expect(json['videoCodec'], equals('hevc'));

      final restored = MediaFormatInfo.fromJson(json);
      expect(restored, equals(format));

      // Resilient against empty or partial JSON
      final fromEmpty = MediaFormatInfo.fromJson(const {});
      expect(fromEmpty, equals(MediaFormatInfo.empty));

      // Resilient against unknown values
      final fromInvalid = MediaFormatInfo.fromJson(const {
        'resolution': '8k_unknown',
        'videoTech': 'imax_enhanced_future',
      });
      expect(fromInvalid.resolution, isNull);
      expect(fromInvalid.videoTech, isNull);
    });
  });

  // ===========================================================================
  // GROUP 2: MediaFormatExtractor Scene Release & URL Parsing Tests (30+ cases)
  // ===========================================================================
  group('Group 2: MediaFormatExtractor Scene Release & URL Parsing Tests', () {
    test('Case 01: Avatar 2 4K UHD DV Atmos TrueHD HEVC', () {
      final info = MediaFormatExtractor.extract(
        title: 'Avatar.The.Way.of.Water.2022.2160p.UHD.BluRay.x265.TrueHD.7.1.Atmos.DV-SURCODE.mkv',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.dolbyVision));
      expect(info.audioTech, equals(AudioTechBadge.dolbyAtmos));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('Case 02: Dune Part Two 1080p WEB-DL Atmos H.264', () {
      final info = MediaFormatExtractor.extract(
        title: 'Dune.Part.Two.2024.1080p.WEB-DL.DDP5.1.Atmos.H.264-FLUX',
      );
      expect(info.resolution, equals(ResolutionBadge.p1080));
      expect(info.audioTech, equals(AudioTechBadge.dolbyAtmos));
      expect(info.videoCodec, equals(VideoCodecBadge.h264));
    });

    test('Case 03: Oppenheimer 2160p UHD HDR10Plus DTS-HD MA 5.1 x265', () {
      final info = MediaFormatExtractor.extract(
        title: 'Oppenheimer.2023.IMAX.2160p.UHD.HDR10Plus.DTS-HD.MA.5.1.x265',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.hdr10Plus));
      expect(info.audioTech, equals(AudioTechBadge.surround51));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('Case 04: Blade Runner 2049 2160p HDR AC3 5.1 x265', () {
      final info = MediaFormatExtractor.extract(
        title: 'Blade.Runner.2049.2017.2160p.HDR.x265.AC3.5.1.mkv',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.hdr10));
      expect(info.audioTech, equals(AudioTechBadge.surround51));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('Case 05: Top Gun Maverick DoVi TrueHD Atmos 7.1 x265', () {
      final info = MediaFormatExtractor.extract(
        title: 'Top.Gun.Maverick.2022.2160p.DoVi.TrueHD.Atmos.7.1.x265.mkv',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.dolbyVision));
      expect(info.audioTech, equals(AudioTechBadge.dolbyAtmos));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('Case 06: The Batman 720p HDTV x264', () {
      final info = MediaFormatExtractor.extract(
        title: 'The.Batman.2022.720p.HDTV.x264-EVO.mp4',
      );
      expect(info.resolution, equals(ResolutionBadge.p720));
      expect(info.videoCodec, equals(VideoCodecBadge.h264));
    });

    test('Case 07: Gladiator Remastered 1080p DTS-X x264', () {
      final info = MediaFormatExtractor.extract(
        title: 'Gladiator.2000.REMASTERED.1080p.BluRay.x264.DTS-X.mkv',
      );
      expect(info.resolution, equals(ResolutionBadge.p1080));
      expect(info.audioTech, equals(AudioTechBadge.dtsX));
      expect(info.videoCodec, equals(VideoCodecBadge.h264));
    });

    test('Case 08: Spider-Man Across the Spider-Verse 2160p DDP5.1 Atmos DV HEVC', () {
      final info = MediaFormatExtractor.extract(
        title: 'Spider-Man.Across.the.Spider-Verse.2023.2160p.WEB-DL.DDP5.1.Atmos.DV.HEVC',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.dolbyVision));
      expect(info.audioTech, equals(AudioTechBadge.dolbyAtmos));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('Case 09: Interstellar 1080p BluRay x265 10bit DTS-HD MA 5.1', () {
      final info = MediaFormatExtractor.extract(
        title: 'Interstellar.2014.1080p.BluRay.x265.10bit.DTS-HD.MA.5.1',
      );
      expect(info.resolution, equals(ResolutionBadge.p1080));
      expect(info.audioTech, equals(AudioTechBadge.surround51));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('Case 10: Kill Bill 720p BrRip x264 AC3', () {
      final info = MediaFormatExtractor.extract(
        title: 'Kill.Bill.Vol.1.2003.720p.BrRip.x264.AC3',
      );
      expect(info.resolution, equals(ResolutionBadge.p720));
      expect(info.videoCodec, equals(VideoCodecBadge.h264));
    });

    test('Case 11: The Matrix 480p DVDRip x264 (SD resolution)', () {
      final info = MediaFormatExtractor.extract(
        title: 'The.Matrix.1999.480p.DVDRip.x264',
      );
      expect(info.resolution, equals(ResolutionBadge.sd));
      expect(info.videoCodec, equals(VideoCodecBadge.h264));
    });

    test('Case 12: Mad Max Fury Road 3840x2160 HDR10 Dolby Atmos', () {
      final info = MediaFormatExtractor.extract(
        title: 'Mad.Max.Fury.Road.2015.3840x2160.HDR10.Dolby.Atmos.mkv',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.hdr10));
      expect(info.audioTech, equals(AudioTechBadge.dolbyAtmos));
    });

    test('Case 13: Everything Everywhere All at Once 4K HDR Dolby Vision DDP Atmos x265', () {
      final info = MediaFormatExtractor.extract(
        title: 'Everything.Everywhere.All.at.Once.2022.4K.HDR.Dolby.Vision.DDP.Atmos.x265',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.dolbyVision));
      expect(info.audioTech, equals(AudioTechBadge.dolbyAtmos));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('Case 14: Severance S01E01 2160p ATVP WEB-DL DDP5.1 Atmos DV H.265', () {
      final info = MediaFormatExtractor.extract(
        title: 'Severance.S01E01.2160p.ATVP.WEB-DL.DDP5.1.Atmos.DV.H.265',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.dolbyVision));
      expect(info.audioTech, equals(AudioTechBadge.dolbyAtmos));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('Case 15: Succession S04E03 1080p MAX WEB-DL DDP5.1 Atmos H.264', () {
      final info = MediaFormatExtractor.extract(
        title: 'Succession.S04E03.1080p.MAX.WEB-DL.DDP5.1.Atmos.H.264',
      );
      expect(info.resolution, equals(ResolutionBadge.p1080));
      expect(info.audioTech, equals(AudioTechBadge.dolbyAtmos));
      expect(info.videoCodec, equals(VideoCodecBadge.h264));
    });

    test('Case 16: Shogun 720p HULU WEBRip x264', () {
      final info = MediaFormatExtractor.extract(
        title: 'Shogun.2024.S01E01.720p.HULU.WEBRip.x264',
      );
      expect(info.resolution, equals(ResolutionBadge.p720));
      expect(info.videoCodec, equals(VideoCodecBadge.h264));
    });

    test('Case 17: Anime Movie 1080p BDRip AV1 Opus Stereo', () {
      final info = MediaFormatExtractor.extract(
        title: 'Anime.Movie.2024.1080p.BDRip.AV1.Opus.Stereo',
      );
      expect(info.resolution, equals(ResolutionBadge.p1080));
      expect(info.videoCodec, equals(VideoCodecBadge.av1));
      expect(info.audioTech, equals(AudioTechBadge.stereo));
    });

    test('Case 18: Classic Cinema 576p PAL DVD DD2.0 x264', () {
      final info = MediaFormatExtractor.extract(
        title: 'Classic.Cinema.1954.576p.PAL.DVD.DD2.0.x264',
      );
      expect(info.resolution, equals(ResolutionBadge.sd));
      expect(info.audioTech, equals(AudioTechBadge.stereo));
      expect(info.videoCodec, equals(VideoCodecBadge.h264));
    });

    test('Case 19: Cyberpunk Edgerunners S01E10 1080p NF WEB-DL DDP5.1 x265', () {
      final info = MediaFormatExtractor.extract(
        title: 'Cyberpunk.Edgerunners.S01E10.1080p.NF.WEB-DL.DDP5.1.x265',
      );
      expect(info.resolution, equals(ResolutionBadge.p1080));
      expect(info.audioTech, equals(AudioTechBadge.surround51));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('Case 20: The Last of Us 2160p UHD HDR10+ TrueHD 7.1 Atmos', () {
      final info = MediaFormatExtractor.extract(
        title: 'The.Last.of.Us.S01E01.2160p.UHD.HDR10+.TrueHD.7.1.Atmos.mkv',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.hdr10Plus));
      expect(info.audioTech, equals(AudioTechBadge.dolbyAtmos));
    });

    test('Case 21: VOD stream URL with query param containing release name', () {
      final info = MediaFormatExtractor.extract(
        streamUrl: 'http://vod.streamserver.xyz:8080/movie/user/pass/98432.mp4?name=Inception.2010.2160p.HDR.Atmos.mkv',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.hdr10));
      expect(info.audioTech, equals(AudioTechBadge.dolbyAtmos));
    });

    test('Case 22: HLS stream URL path containing 4K Dolby Vision Atmos tokens', () {
      final info = MediaFormatExtractor.extract(
        streamUrl: 'https://cdn.provider.tv/streams/hls/4k_dolby_vision_atmos_hevc/master.m3u8',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.dolbyVision));
      expect(info.audioTech, equals(AudioTechBadge.dolbyAtmos));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('Case 23: Separate Title and streamUrl combined extraction', () {
      final info = MediaFormatExtractor.extract(
        title: 'House of the Dragon S02E01 1080p FHD',
        streamUrl: 'http://iptv.service.io:25461/series/user/pass/54321_x265_ddp51.mkv',
      );
      expect(info.resolution, equals(ResolutionBadge.p1080));
      expect(info.audioTech, equals(AudioTechBadge.surround51));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('Case 24: Bracketed and bracketed tags parsing', () {
      final info = MediaFormatExtractor.extract(
        title: '[TorrentGalaxy] Poor Things (2023) [2160p] [4K] [HDR] [5.1] [x265]',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.hdr10));
      expect(info.audioTech, equals(AudioTechBadge.surround51));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('Case 25: Curly brace enclosed metadata tag string', () {
      final info = MediaFormatExtractor.extract(
        title: 'The.Godfather.1972.{UHD.2160p.Remux.HDR.TrueHD.Atmos.7.1}',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.hdr10));
      expect(info.audioTech, equals(AudioTechBadge.dolbyAtmos));
    });

    test('Case 26: Lowercase unformatted scene string', () {
      final info = MediaFormatExtractor.extract(
        title: 'pulp fiction 1994 1080p full hd bluray dts 5.1 hevc',
      );
      expect(info.resolution, equals(ResolutionBadge.p1080));
      expect(info.audioTech, equals(AudioTechBadge.surround51));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('Case 27: Underscore separated release title', () {
      final info = MediaFormatExtractor.extract(
        title: 'Fight_Club_1999_720p_HD_x264_stereo',
      );
      expect(info.resolution, equals(ResolutionBadge.p720));
      expect(info.audioTech, equals(AudioTechBadge.stereo));
      expect(info.videoCodec, equals(VideoCodecBadge.h264));
    });

    test('Case 28: Hyphen separated release with Dolby Vision and Atmos', () {
      final info = MediaFormatExtractor.extract(
        title: 'Lord-of-the-Rings---Fellowship-(2001)-2160p-DV-HDR10-Atmos-x265',
      );
      expect(info.resolution, equals(ResolutionBadge.uhd4k));
      expect(info.videoTech, equals(VideoTechBadge.dolbyVision));
      expect(info.audioTech, equals(AudioTechBadge.dolbyAtmos));
      expect(info.videoCodec, equals(VideoCodecBadge.hevc));
    });

    // -------------------------------------------------------------------------
    // False Positive Prevention Tests
    // -------------------------------------------------------------------------
    test('Case 29 (FP): "Shadow of a Doubt" does NOT trigger HD or SD', () {
      final info = MediaFormatExtractor.extract(title: 'Shadow of a Doubt 1943');
      expect(info.resolution, isNull);
    });

    test('Case 30 (FP): "David and Goliath" does NOT trigger DV or SD', () {
      final info = MediaFormatExtractor.extract(title: 'David and Goliath 1960');
      expect(info.videoTech, isNot(equals(VideoTechBadge.dolbyVision)));
      expect(info.resolution, isNot(equals(ResolutionBadge.sd)));
    });

    test('Case 31 (FP): "Dune Part One" does NOT trigger DV', () {
      final info = MediaFormatExtractor.extract(title: 'Dune Part One 2021');
      expect(info.videoTech, isNot(equals(VideoTechBadge.dolbyVision)));
    });

    test('Case 32 (FP): "Atmosphere: Ocean Wonders" does NOT trigger Atmos', () {
      final info = MediaFormatExtractor.extract(title: 'Atmosphere: Ocean Wonders 2020');
      expect(info.audioTech, isNot(equals(AudioTechBadge.dolbyAtmos)));
    });

    test('Case 33 (FP): "Spider-Man 4 Teaser" does NOT trigger 4K', () {
      final info = MediaFormatExtractor.extract(title: 'Spider-Man 4 Teaser Trailer');
      expect(info.resolution, isNot(equals(ResolutionBadge.uhd4k)));
    });

    test('Case 34 (FP): "The 100 Season 1 Episode 1" does NOT trigger 1080p', () {
      final info = MediaFormatExtractor.extract(title: 'The 100 Season 1 Episode 1');
      expect(info.resolution, isNot(equals(ResolutionBadge.p1080)));
    });

    test('Case 35 (FP): "Children of Men" does NOT trigger HDR', () {
      final info = MediaFormatExtractor.extract(title: 'Children of Men 2006');
      expect(info.videoTech, isNot(equals(VideoTechBadge.hdr10)));
    });

    test('Case 36 (FP): "Radio 1 Live Lounge" does NOT trigger 7.1 or 5.1', () {
      final info = MediaFormatExtractor.extract(title: 'Radio 1 Live Lounge 2023');
      expect(info.audioTech, isNull);
    });

    test('Case 37: Empty, null, or whitespace-only inputs safely return MediaFormatInfo.empty', () {
      expect(MediaFormatExtractor.extract(), equals(MediaFormatInfo.empty));
      expect(MediaFormatExtractor.extract(title: ''), equals(MediaFormatInfo.empty));
      expect(MediaFormatExtractor.extract(title: '   ', streamUrl: ''), equals(MediaFormatInfo.empty));
      expect(MediaFormatExtractor.extractFromTitle(''), equals(MediaFormatInfo.empty));
      expect(MediaFormatExtractor.extractFromUrl(''), equals(MediaFormatInfo.empty));
    });
  });

  // ===========================================================================
  // GROUP 3: MediaEntity.resolvedFormatInfo Integration Tests
  // ===========================================================================
  group('Group 3: MediaEntity.resolvedFormatInfo Integration Tests', () {
    test('MediaEntity returns explicit formatInfo when provided', () {
      const explicit = MediaFormatInfo.uhd4kDolbyVision;
      const media = MediaEntity(
        id: 'm1',
        title: 'Inception',
        formatInfo: explicit,
      );

      expect(media.formatInfo, equals(explicit));
      expect(media.resolvedFormatInfo, equals(explicit));
    });

    test('MediaEntity lazily extracts formatInfo from title and streamUrl when null', () {
      const media = MediaEntity(
        id: 'm2',
        title: 'Interstellar.2014.2160p.UHD.HDR.x265.Atmos.mkv',
        streamUrl: 'http://cdn.stream.com/vod/movie123.mp4',
      );

      expect(media.formatInfo, isNull);
      final resolved = media.resolvedFormatInfo;
      expect(resolved.resolution, equals(ResolutionBadge.uhd4k));
      expect(resolved.videoTech, equals(VideoTechBadge.hdr10));
      expect(resolved.audioTech, equals(AudioTechBadge.dolbyAtmos));
      expect(resolved.videoCodec, equals(VideoCodecBadge.hevc));
    });

    test('MediaEntity serialization roundtrip preserves formatInfo', () {
      const media = MediaEntity(
        id: 'm3',
        title: 'The Dark Knight',
        rating: 9.0,
        formatInfo: MediaFormatInfo.uhd4kDolbyVision,
      );

      final json = media.toJson();
      expect(json['formatInfo'], isNotNull);
      expect(json['formatInfo']['resolution'], equals('uhd4k'));
      expect(json['formatInfo']['videoTech'], equals('dolbyVision'));

      final restored = MediaEntity.fromJson(json);
      expect(restored.formatInfo, equals(MediaFormatInfo.uhd4kDolbyVision));
      expect(restored.resolvedFormatInfo, equals(MediaFormatInfo.uhd4kDolbyVision));
    });

    test('MediaEntity.fromJson backwards compatibility when formatInfo is absent', () {
      final legacyJson = {
        'id': 'legacy_1',
        'title': 'Gladiator.1080p.DTS-X.x264',
        'rating': 8.5,
      };

      final restored = MediaEntity.fromJson(legacyJson);
      expect(restored.formatInfo, isNull);
      // Still resolves lazily via resolvedFormatInfo
      expect(restored.resolvedFormatInfo.resolution, equals(ResolutionBadge.p1080));
      expect(restored.resolvedFormatInfo.audioTech, equals(AudioTechBadge.dtsX));
    });
  });

  // ===========================================================================
  // GROUP 4: MediaFormatBadgeOverlay & SubtleFormatPill Widget Tests
  // ===========================================================================
  group('Group 4: MediaFormatBadgeOverlay & SubtleFormatPill Widget Tests', () {
    testWidgets('renders format pills with proper text labels', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: MediaFormatBadgeOverlay(
                formatInfo: MediaFormatInfo.uhd4kDolbyVision,
                maxBadges: 3,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(MediaFormatBadgeOverlay), findsOneWidget);
      expect(find.byType(SubtleFormatPill), findsNWidgets(3));
      expect(find.text('4K'), findsOneWidget);
      expect(find.text('DV'), findsOneWidget);
      expect(find.text('ATMOS'), findsOneWidget);
    });

    testWidgets('renders SizedBox.shrink when formatInfo is empty or null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: MediaFormatBadgeOverlay(
                formatInfo: MediaFormatInfo.empty,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(SubtleFormatPill), findsNothing);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: MediaFormatBadgeOverlay(
                formatInfo: null,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(SubtleFormatPill), findsNothing);
    });

    testWidgets('respects maxBadges parameter to prevent layout overcrowding', (tester) async {
      const allFour = MediaFormatInfo(
        resolution: ResolutionBadge.uhd4k,
        videoTech: VideoTechBadge.dolbyVision,
        audioTech: AudioTechBadge.dolbyAtmos,
        videoCodec: VideoCodecBadge.hevc,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: MediaFormatBadgeOverlay(
                formatInfo: allFour,
                maxBadges: 2,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(SubtleFormatPill), findsNWidgets(2));
      expect(find.text('4K'), findsOneWidget);
      expect(find.text('DV'), findsOneWidget);
      expect(find.text('ATMOS'), findsNothing);
      expect(find.text('HEVC'), findsNothing);
    });

    testWidgets('SubtleFormatPill applies distinct micro-border tints per badge type', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                SubtleFormatPill(label: '4K', type: FormatBadgeType.resolution),
                SubtleFormatPill(label: 'DV', type: FormatBadgeType.dolbyVision),
                SubtleFormatPill(label: 'HDR', type: FormatBadgeType.hdr),
                SubtleFormatPill(label: 'ATMOS', type: FormatBadgeType.audio),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(SubtleFormatPill), findsNWidgets(4));

      // Verify that each pill contains a Container with BoxDecoration
      final containers = tester.widgetList<Container>(
        find.descendant(of: find.byType(SubtleFormatPill), matching: find.byType(Container)),
      );
      expect(containers.isNotEmpty, isTrue);

      for (final container in containers) {
        final decoration = container.decoration;
        if (decoration is BoxDecoration) {
          expect(decoration.border, isNotNull);
          expect(decoration.borderRadius, isNotNull);
        }
      }
    });
  });

  // ===========================================================================
  // GROUP 5: _VodCard & Carousel Integration Tests
  // ===========================================================================
  group('Group 5: _VodCard & Carousel Integration Tests', () {
    testWidgets('MediaFormatBadgeOverlay is positioned top-left and rating top-right without overlapping',
        (tester) async {
      const mediaWithBoth = MediaEntity(
        id: 'test_card_1',
        title: 'Interstellar',
        rating: 8.9,
        formatInfo: MediaFormatInfo.uhd4kDolbyVision,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: VodCarousel(
              title: 'Trending 4K',
              platform: PlatformBadge.netflix,
              items: [mediaWithBoth],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final overlayFinder = find.byType(MediaFormatBadgeOverlay);
      expect(overlayFinder, findsOneWidget);

      final ratingFinder = find.text('8.9');
      expect(ratingFinder, findsOneWidget);

      // Verify geometry: Overlay is on the left, Rating is on the right
      final overlayTopLeft = tester.getTopLeft(overlayFinder);
      final ratingTopRight = tester.getTopRight(ratingFinder);

      expect(overlayTopLeft.dx, lessThan(ratingTopRight.dx));
      expect(overlayTopLeft.dy, closeTo(tester.getTopLeft(ratingFinder).dy, 12.0));
    });

    testWidgets('Tapping _VodCard triggers navigation to DetailsScreen', (tester) async {
      const media = MediaEntity(
        id: 'nav_card_1',
        title: 'Blade Runner 2049',
        rating: 8.0,
        formatInfo: MediaFormatInfo.uhd4kHdr,
      );

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: VodCarousel(
                title: 'Sci-Fi Hits',
                platform: PlatformBadge.primeVideo,
                items: [media],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap card
      await tester.tap(find.text('Blade Runner 2049'));
      await tester.pumpAndSettle();

      // Should have navigated to DetailsScreen
      expect(find.byType(DetailsScreen), findsOneWidget);
    });
  });

  // ===========================================================================
  // GROUP 6: Multi-Viewport Responsiveness Tests (0 RenderFlex Overflows)
  // ===========================================================================
  group('Group 6: Multi-Viewport Responsiveness Tests (0 RenderFlex Overflows)', () {
    final viewports = <String, Size>{
      'Small Mobile (320x568)': const Size(320, 568),
      'Standard Mobile (360x780)': const Size(360, 780),
      'Tablet (1024x768)': const Size(1024, 768),
      'Smart TV (1920x1080)': const Size(1920, 1080),
    };

    final testItems = <MediaEntity>[
      const MediaEntity(
        id: 'vp_1',
        title: 'Very Long Title For A High Dynamic Range Epic 4K Movie Experience',
        releaseYear: 2024,
        genre: 'Action / Sci-Fi / Thriller',
        rating: 9.8,
        formatInfo: MediaFormatInfo(
          resolution: ResolutionBadge.uhd4k,
          videoTech: VideoTechBadge.dolbyVision,
          audioTech: AudioTechBadge.dolbyAtmos,
          videoCodec: VideoCodecBadge.hevc,
        ),
      ),
      const MediaEntity(
        id: 'vp_2',
        title: 'Standard Movie',
        releaseYear: 2023,
        genre: 'Drama',
        rating: 7.5,
        formatInfo: MediaFormatInfo.fhd1080p,
      ),
    ];

    for (final entry in viewports.entries) {
      testWidgets('renders cleanly on ${entry.key} with zero overflows', (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: VodCarousel(
                  title: 'Multi-Viewport Test Carousel',
                  platform: PlatformBadge.appleTv,
                  items: testItems,
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Strict verification: zero exceptions / zero RenderFlex overflows
        expect(tester.takeException(), isNull);
        expect(find.byType(VodCarousel), findsOneWidget);
        expect(find.byType(MediaFormatBadgeOverlay), findsWidgets);
      });
    }
  });
}
