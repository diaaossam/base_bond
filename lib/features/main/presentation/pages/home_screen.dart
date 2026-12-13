import 'package:auto_route/auto_route.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/main/presentation/cubit/banner/banners_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/dependencies/injectable_dependencies.dart';
import '../widget/home/banner/home_banner_popup_dialog.dart';
import '../widget/home/home_body.dart';

@RoutePage()
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Set<String> _shownPopupKeys = {};
  bool _isShowingPopups = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<BannersCubit>(),
      child: BlocListener<BannersCubit, BaseState<List<BannersModel>>>(
        listenWhen: (previous, current) =>
            current.isSuccess && previous.data != current.data,
        listener: (context, state) {
          _showOrderedPopups(context, state.data ?? []);
        },
        child: const Scaffold(body: HomeBody()),
      ),
    );
  }

  Future<void> _showOrderedPopups(
    BuildContext context,
    List<BannersModel> banners,
  ) async {
    if (_isShowingPopups) {
      return;
    }

    final popups = banners.where((banner) {
      return banner.isOverlay && !_shownPopupKeys.contains(_popupKey(banner));
    }).toList()..sort(_compareByDisplayOrder);

    if (popups.isEmpty) {
      return;
    }

    _isShowingPopups = true;
    try {
      for (final popup in popups) {
        if (!mounted) {
          break;
        }

        _shownPopupKeys.add(_popupKey(popup));
        final openedProducts = await HomeBannerPopupDialog.show(
          context: context,
          banner: popup,
        );
        if (openedProducts == true) {
          break;
        }
      }
    } finally {
      _isShowingPopups = false;
    }
  }

  int _compareByDisplayOrder(BannersModel first, BannersModel second) {
    final orderCompare = first.normalizedDisplayOrder.compareTo(
      second.normalizedDisplayOrder,
    );
    if (orderCompare != 0) {
      return orderCompare;
    }
    return (first.id ?? 0).compareTo(second.id ?? 0);
  }

  String _popupKey(BannersModel banner) {
    if (banner.id != null) {
      return banner.id.toString();
    }
    return '${banner.normalizedDisplayOrder}_${banner.image}_${banner.title}';
  }
}
