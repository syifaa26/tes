import 'package:flutter_test/flutter_test.dart';
import 'package:q_fuel/core/services/location_service.dart';
import 'package:q_fuel/core/services/station_actions.dart';
import 'package:q_fuel/features/station/presentation/cubit/station_cubit.dart';
import 'station_test_support.dart';

void main() {
  late TestStations repository;
  late TestLocation location;
  late StationCubit cubit;
  setUp(() {
    repository = TestStations();
    location = TestLocation();
    cubit = StationCubit(
      repository,
      location,
      StationActions(launch: (_) async => false),
    );
  });
  tearDown(() async {
    await cubit.close();
    await repository.close();
  });

  test(
    'muat tanpa permintaan lokasi, pencarian nama/alamat dan filter favorit',
    () async {
      await cubit.load();
      expect(location.calls, 0);
      expect(cubit.state.visible.length, 2);
      cubit.search('  BALIKPAPAN UTARA  ');
      expect(cubit.state.visible.single.name, 'SPBU Kilo 4');
      await cubit.favorite(cubit.state.visible.single);
      cubit.favorites(true);
      expect(cubit.state.visible.single.favorite, isTrue);
      cubit.search('MT HARYONO');
      expect(cubit.state.visible, isEmpty);
      cubit.favorites(false);
      expect(cubit.state.visible.single.name, 'SPBU Pertamina MT Haryono');
    },
  );
  test(
    'jarak mengurutkan katalog dan seluruh kegagalan menghapus jarak lama',
    () async {
      await cubit.load();
      await cubit.nearest();
      expect(cubit.state.visible.first.name, 'SPBU Pertamina MT Haryono');
      expect(cubit.state.point, isNotNull);
      for (final issue in LocationIssue.values) {
        location.failure = issue;
        await cubit.nearest();
        expect(cubit.state.point, isNull);
        expect(cubit.state.issue, issue);
        expect(cubit.state.visible.first.name, 'SPBU Kilo 4');
        cubit.search('Utara');
        expect(cubit.state.visible.length, 1);
        cubit.search('');
      }
    },
  );
  test(
    'lokasi jauh menjelaskan cakupan dan gagal favorit tidak menampilkan sukses',
    () async {
      await cubit.load();
      location.point = const GeoPoint(0, 0);
      await cubit.nearest();
      expect(cubit.state.outsideCoverage, isTrue);
      repository.failSave = true;
      await cubit.favorite(cubit.state.visible.first);
      expect(cubit.state.error, contains('gagal'));
      expect(cubit.state.stations.any((s) => s.favorite), isFalse);
    },
  );
  test(
    'gagal muat dapat dicoba kembali tanpa katalog demo pengganti',
    () async {
      repository.failLoad = true;
      await cubit.load();
      expect(cubit.state.error, isNotNull);
      expect(cubit.state.stations, isEmpty);
      repository.failLoad = false;
      await cubit.load();
      expect(cubit.state.error, isNull);
      expect(cubit.state.stations.length, 2);
    },
  );
}
