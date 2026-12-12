import 'package:aarongonzales01/features/user/shop/model/wish_list_model.dart';
import 'package:aarongonzales01/networks/rx_base.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';
import 'api.dart';

final class WishListRx extends RxResponseInt<WishListModel> {
  final api = WishListApi.instance;

  WishListRx({required super.empty, required super.dataFetcher});

  final ValueNotifier<bool> isLoading = ValueNotifier(false);
  final ValueNotifier<Set<String>> wishlistedSlugs =
      ValueNotifier<Set<String>>({});

  ValueStream<WishListModel> get getWishListData => dataFetcher.stream;

  bool isWishlisted(String? slug) {
    if (slug == null || slug.isEmpty) return false;
    return wishlistedSlugs.value.contains(slug);
  }

  void updateWishlistStatus(String slug, bool isFav) {
    final current = Set<String>.from(wishlistedSlugs.value);
    if (isFav) {
      current.add(slug);
    } else {
      current.remove(slug);
    }
    wishlistedSlugs.value = current;
  }

  Future<WishListModel?> fetchWishList({
    String? search,
    int? page,
    int? perPage,
  }) async {
    isLoading.value = true;
    try {
      final data = await api.getWishList(
        search: search,
        page: page,
        perPage: perPage,
      );
      handleSuccessWithReturn(data);

      if (search == null || search.isEmpty) {
        final slugs = (data.data?.data ?? [])
            .map((e) => e.slug)
            .where((s) => s != null && s.isNotEmpty)
            .cast<String>()
            .toSet();
        wishlistedSlugs.value = slugs;
      } else {
        final current = Set<String>.from(wishlistedSlugs.value);
        for (final item in data.data?.data ?? []) {
          if (item.slug != null && item.slug!.isNotEmpty) {
            current.add(item.slug!);
          }
        }
        wishlistedSlugs.value = current;
      }

      return data;
    } catch (error) {
      handleErrorWithReturn(error);
      return null;
    } finally {
      isLoading.value = false;
    }
  }
}
