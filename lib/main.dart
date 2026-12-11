import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/database/app_database.dart';
import 'features/vehicle/data/vehicle_repository.dart';
import 'features/fuel_log/data/fuel_log_repository.dart';
import 'features/station/data/overpass_station_service.dart';
import 'features/station/data/station_repository.dart';
import 'core/services/location_service.dart';
import 'core/services/station_actions.dart';
import 'core/services/backup_file_service.dart';
import 'features/settings/data/backup_repository.dart';
import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final entry in {
      'Roboto': 'docs/licenses/Roboto-LICENSE.txt',
      'Katalog SPBU (ODbL-1.0)': 'docs/licenses/StationCatalog-NOTICE.txt',
      'Material Icons (font bawaan Flutter)':
          'docs/licenses/MaterialIcons-LICENSE.txt',
    }.entries) {
      yield LicenseEntryWithLineBreaks([
        entry.key,
      ], await rootBundle.loadString(entry.value));
    }
  });
  await initializeDateFormatting('id_ID', null);
  runApp(const QFuelApp());
}

class QFuelApp extends StatelessWidget {
  const QFuelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => AppDatabase(),
      dispose: (store) => store.dispose(),
      child: MultiRepositoryProvider(
        providers: [
          RepositoryProvider(
            create: (context) => StationRepository(
              context.read<AppDatabase>(),
              remote: OverpassStationService(),
            ),
            dispose: (repository) => repository.close(),
          ),
          RepositoryProvider(create: (_) => LocationService()),
          RepositoryProvider(create: (_) => StationActions()),
          RepositoryProvider(create: (_) => BackupFileService()),
          RepositoryProvider(
            create: (context) => BackupRepository(
              context.read<AppDatabase>(),
              prepareStations: context.read<StationRepository>().initialize,
            ),
          ),
          RepositoryProvider(
            create: (context) => VehicleRepository(context.read<AppDatabase>()),
          ),
          RepositoryProvider(
            create: (context) => FuelLogRepository(
              context.read<AppDatabase>(),
              prepareStations: context.read<StationRepository>().initialize,
            ),
          ),
        ],
        child: MaterialApp.router(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}
