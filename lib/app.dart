import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/core/services/keyboard_dismis.dart';
import 'package:bond/core/services/notification_service/ticket_notifications.dart';
import 'package:bond/core/services/realtime/realtime_session.dart';
import 'package:bond/features/product/presentation/widgets/compare/compare_selection_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'config/helper/context_helper.dart';
import 'config/router/app_router.dart';
import 'core/bloc/helper/app_bloc.dart';
import 'config/theme/app_theme.dart';
import 'core/bloc/global_cubit/global_cubit.dart';
import 'core/utils/app_strings.dart';
import 'generated/l10n.dart';

class AppRestart extends StatefulWidget {
  const AppRestart({super.key});

  static void restart(BuildContext context) {
    context.findAncestorStateOfType<_AppRestartState>()?.restart();
  }

  @override
  State<AppRestart> createState() => _AppRestartState();
}

class _AppRestartState extends State<AppRestart> {
  Key _appKey = UniqueKey();

  void restart() {
    setState(() => _appKey = UniqueKey());
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _appKey, child: MyApp());
  }
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final _appRouter = AppRouter();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: AppBloc.providers,
      child: Builder(
        builder: (context) {
          return BlocBuilder<GlobalCubit, void>(
            builder: (context, state) {
              final bloc = context.read<GlobalCubit>();
              AppRouterHost.current = _appRouter;
              return ScreenUtilInit(
                designSize: const Size(360, 850),
                minTextAdapt: true,
                splitScreenMode: true,
                child: MaterialApp.router(
                  scaffoldMessengerKey: NavigationService.navigatorKey,
                  routerConfig: _appRouter.config(navigatorObservers: () => []),
                  title: AppStrings.appName,
                  builder: (context, child) {
                    return SafeArea(
                      bottom: true,
                      left: false,
                      right: false,
                      top: false,
                      child: DismissKeyboard(
                        child: CompareSelectionOverlay(
                          router: _appRouter,
                          child: _RealtimeLifecycle(
                            child: child ?? const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    );
                  },
                  debugShowCheckedModeBanner: false,
                  theme: ThemeManger.appTheme(language: bloc.language),
                  darkTheme: ThemeManger.blackTheme(language: bloc.language),
                  locale: bloc.locale,
                  themeMode: bloc.themeMode,
                  localizationsDelegates: const [
                    S.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  supportedLocales: S.delegate.supportedLocales,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _RealtimeLifecycle extends StatefulWidget {
  const _RealtimeLifecycle({required this.child});

  final Widget child;

  @override
  State<_RealtimeLifecycle> createState() => _RealtimeLifecycleState();
}

class _RealtimeLifecycleState extends State<_RealtimeLifecycle>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      TicketNotifications.flush();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      sl<RealtimeSession>().onResume();
      TicketNotifications.flush();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
