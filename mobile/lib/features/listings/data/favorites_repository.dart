import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final favoritesProvider =
    StateNotifierProvider<FavoritesController, Set<String>>(
      (_) => FavoritesController(),
    );

class FavoritesController extends StateNotifier<Set<String>> {
  FavoritesController() : super(<String>{}) {
    _restore();
  }

  static const _storageKey = 'favorite_listing_ids';

  Future<void> _restore() async {
    final values = (await SharedPreferences.getInstance()).getStringList(
      _storageKey,
    );
    if (values != null) state = values.toSet();
  }

  Future<void> toggle(String id) async {
    final next = {...state};
    next.contains(id) ? next.remove(id) : next.add(id);
    state = next;
    await (await SharedPreferences.getInstance()).setStringList(
      _storageKey,
      next.toList(),
    );
  }
}
