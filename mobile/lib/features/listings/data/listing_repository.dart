import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/api_config.dart';
import '../domain/listing.dart';

final dioProvider = Provider(
  (_) => Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 12),
    ),
  ),
);
final listingRepositoryProvider = Provider(
  (ref) => ListingRepository(ref.watch(dioProvider)),
);
final filtersProvider = StateProvider((_) => const ListingFilters());
final listingsProvider = FutureProvider.autoDispose<List<Listing>>(
  (ref) =>
      ref.watch(listingRepositoryProvider).search(ref.watch(filtersProvider)),
);

class ListingRepository {
  ListingRepository(this._dio);
  final Dio _dio;
  Future<List<Listing>> search(ListingFilters filters) async {
    final response = await _dio.get(
      '/listings',
      queryParameters: filters.toQuery(),
    );
    return (response.data['content'] as List)
        .map((e) => Listing.fromJson(e))
        .toList();
  }

  Future<Listing> get(String id) async =>
      Listing.fromJson((await _dio.get('/listings/$id')).data);
}
