import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'config/env_config.dart';
import 'cubit/home/home_cubit.dart';
import 'repositories/movie_repository.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme/vodex_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!EnvConfig.isConfigured) {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // Fallback safely when built with --dart-define-from-file=.env on web/static hosts.
    }
  }
  runApp(NobarBarengApp(movieRepository: MovieRepository()));
}

class NobarBarengApp extends StatelessWidget {
  const NobarBarengApp({
    super.key,
    required this.movieRepository,
  });

  final MovieRepository movieRepository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<MovieRepository>.value(
      value: movieRepository,
      child: MaterialApp(
        title: 'Movienight',
        debugShowCheckedModeBanner: false,
        theme: VodexTheme.darkTheme,
        home: BlocProvider(
          create: (_) => HomeCubit(movieRepository)..loadHome(),
          child: const HomeScreen(),
        ),
      ),
    );
  }
}
