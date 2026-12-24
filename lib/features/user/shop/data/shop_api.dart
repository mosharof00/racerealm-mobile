import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:intl/intl.dart';

double _money(Object? value) => double.tryParse('${value ?? ''}') ?? 0;
int _int(Object? value) => int.tryParse('${value ?? ''}') ?? 0;
int? _intOrNull(Object? value) => value == null ? null : int.tryParse('$value');

String? _text(Object? value) {
  final s = value?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

final _usd = NumberFormat.currency(
  locale: 'en_US',
  symbol: '\$',
  decimalDigits: 2,
);

/// "$1,250.00".
String shopMoney(double amount) => _usd.format(amount);

/// "1,200 pts".
String shopPoints(int points) =>
    "${NumberFormat.decimalPattern('en_US').format(points)} pts";

Map<String, dynamic> _data(Object? body) =>
    Map<String, dynamic>.from((body as Map)['data'] as Map);

/// One choice, e.g. Size with S, M and L.
final class ProductOption {
  const ProductOption(this.name, this.values, {this.colors = const {}});

  final String name;
  final List<String> values;

  /// Hex colours by value, for colour swatches.
  final Map<String, String> colors;

  bool get isColor => colors.isNotEmpty;
}

/// One buyable version of a product (a simple product has exactly one).
final class ProductVariant {
  const ProductVariant({
    required this.sku,
    required this.price,
    required this.regularPrice,
    required this.points,
    required this.available,
    required this.inStock,
    required this.values,
    this.imageUrl,
  });

  final String sku;
  final double price;
  final double regularPrice;
  final int points;

  /// How many can be bought; null when unlimited.
  final int? available;
  final bool inStock;
  final Map<String, String> values;
  final String? imageUrl;

  bool get onSale => regularPrice > price + 0.001;

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    final values = json['attribute_values'];
    final regular = _money(json['regular_price']);
    final sale = _text(json['sale_price']) == null
        ? null
        : _money(json['sale_price']);
    return ProductVariant(
      sku: json['sku']?.toString() ?? '',
      price: sale != null && sale > 0 && sale < regular ? sale : regular,
      regularPrice: regular,
      points: _int(json['points_price']),
      available: _intOrNull(json['available_quantity']),
      inStock: json['in_stock'] != false,
      values: values is Map
          ? values.map((k, v) => MapEntry('$k', '$v'))
          : const {},
      imageUrl: _text(json['image_url']),
    );
  }
}

final class ProductDetail {
  const ProductDetail({
    required this.slug,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.options,
    required this.variants,
    required this.isWishlisted,
  });

  final String slug;
  final String name;
  final String description;
  final String? imageUrl;
  final String? category;
  final List<ProductOption> options;
  final List<ProductVariant> variants;
  final bool isWishlisted;

  bool get inStock => variants.any((v) => v.inStock);

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    final options = <ProductOption>[];
    for (final row in (json['attributes'] as List? ?? const [])) {
      if (row is! Map) continue;
      final values = [
        for (final v in (row['values'] as List? ?? const [])) '$v',
      ];
      final meta = row['metadata'];
      options.add(
        ProductOption(
          row['name']?.toString() ?? '',
          values,
          colors: meta is Map
              ? meta.map((k, v) => MapEntry('$k', '$v'))
              : const {},
        ),
      );
    }
    final category = json['category'];
    return ProductDetail(
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: _stripHtml(json['description']?.toString() ?? ''),
      imageUrl: _text(json['featured_image_full_url']),
      category: category is Map ? _text(category['name']) : null,
      options: options.where((o) => o.values.length > 1).toList(),
      variants: [
        for (final v in (json['variations'] as List? ?? const []))
          if (v is Map) ProductVariant.fromJson(Map<String, dynamic>.from(v)),
      ],
      isWishlisted: json['is_wishlisted'] == true,
    );
  }

  /// The variant matching every chosen value, or null while incomplete.
  ProductVariant? variantFor(Map<String, String> choice) {
    if (variants.length == 1 && options.isEmpty) return variants.first;
    for (final v in variants) {
      if (options.every((o) => v.values[o.name] == choice[o.name])) return v;
    }
    return null;
  }

  /// Whether [value] for [option] can still be bought with the other
  /// choices already made.
  bool canChoose(
    ProductOption option,
    String value,
    Map<String, String> choice,
  ) {
    return variants.any(
      (v) =>
          v.inStock &&
          v.values[option.name] == value &&
          choice.entries.every(
            (c) => c.key == option.name || v.values[c.key] == c.value,
          ),
    );
  }

  /// The first value of each option that can still be bought, in the
  /// order the shop lists them (e.g. S, then Black), so the page opens
  /// ready to buy.
  Map<String, String> firstChoice() {
    final choice = <String, String>{};
    for (final option in options) {
      for (final value in option.values) {
        if (canChoose(option, value, choice)) {
          choice[option.name] = value;
          break;
        }
      }
    }
    return choice;
  }
}

String _stripHtml(String html) => html
    .replaceAll(RegExp(r'<br\s*/?>|</p>', caseSensitive: false), '\n')
    .replaceAll(RegExp(r'<[^>]+>'), '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&')
    .replaceAll(RegExp(r'\n{3,}'), '\n\n')
    .trim();

final class CartLine {
  const CartLine({
    required this.sku,
    required this.slug,
    required this.name,
    required this.price,
    required this.points,
    required this.quantity,
    required this.available,
    required this.isAvailable,
    required this.options,
    this.imageUrl,
  });

  final String sku;
  final String slug;
  final String name;
  final double price;
  final int points;
  final int quantity;
  final int? available;
  final bool isAvailable;
  final Map<String, String> options;
  final String? imageUrl;

  /// "S · Blue".
  String get optionsLabel => options.values.join(' · ');

  bool get canAddOne => available == null || quantity < available!;

  factory CartLine.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'];
    return CartLine(
      sku: json['sku']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      price: _money(json['final_price']),
      points: _int(json['points_price']),
      quantity: _int(json['quantity']),
      available: _intOrNull(json['available_quantity']),
      isAvailable: json['is_available'] != false,
      options: attrs is Map
          ? attrs.map((k, v) => MapEntry('$k', '$v'))
          : const {},
      imageUrl: _text(json['featured_image_full_url']),
    );
  }
}

final class Cart {
  const Cart({
    required this.lines,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.shipping,
    required this.total,
    required this.pointDiscount,
    required this.pointsForDiscount,
    required this.totalWithPoints,
    required this.totalPoints,
    required this.pointsBalance,
    required this.cardEnabled,
    required this.pointsEnabled,
    required this.pointsAffordable,
    required this.needsAddress,
  });

  final List<CartLine> lines;
  final double subtotal;
  final double discount;
  final double tax;
  final double shipping;

  /// Without points.
  final double total;
  final double pointDiscount;
  final int pointsForDiscount;
  final double totalWithPoints;

  /// Points needed to pay for everything with points.
  final int totalPoints;
  final int pointsBalance;
  final bool cardEnabled;
  final bool pointsEnabled;
  final bool pointsAffordable;
  final bool needsAddress;

  bool get isEmpty => lines.isEmpty;
  int get count => lines.fold(0, (sum, l) => sum + l.quantity);
  bool get hasUnavailable => lines.any((l) => !l.isAvailable);

  factory Cart.fromJson(Map<String, dynamic> json) {
    final info = json['order_info'] as Map? ?? const {};
    final pay = json['payment_options'] as Map? ?? const {};
    return Cart(
      lines: [
        for (final row in (json['items'] as List? ?? const []))
          if (row is Map) CartLine.fromJson(Map<String, dynamic>.from(row)),
      ],
      subtotal: _money(info['sub_total_amount']),
      discount: _money(info['discount_amount']),
      tax: _money(info['total_tax_amount']),
      shipping: _money(info['total_shipping_fee_amount']),
      total: _money(info['grand_total_amount']),
      pointDiscount: _money(info['point_discount_available']),
      pointsForDiscount: _int(info['points_for_discount']),
      totalWithPoints: _money(info['grand_total_with_points']),
      totalPoints: _int(info['total_points_price']),
      pointsBalance: _int(json['points_balance']),
      cardEnabled: pay['card'] == true,
      pointsEnabled: pay['points'] == true,
      pointsAffordable: pay['points_affordable'] == true,
      needsAddress: json['needs_address'] != false,
    );
  }
}

/// Where the order is sent.
final class ShippingAddress {
  const ShippingAddress({
    required this.name,
    required this.phone,
    required this.addressLine,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
  });

  final String name;
  final String phone;
  final String addressLine;
  final String city;
  final String state;
  final String postalCode;
  final String country;

  Map<String, String> toJson() => {
    'name': name.trim(),
    'phone': phone.trim(),
    'address_line': addressLine.trim(),
    'city': city.trim(),
    'state': state.trim(),
    'postal_code': postalCode.trim(),
    'country': country.trim(),
  };

  static ShippingAddress? fromJson(Object? json) {
    if (json is! Map) return null;
    String v(String key) => json[key]?.toString() ?? '';
    return ShippingAddress(
      name: v('name'),
      phone: v('phone'),
      addressLine: v('address_line'),
      city: v('city'),
      state: v('state'),
      postalCode: v('postal_code'),
      country: v('country'),
    );
  }

  /// The fields still empty, in plain words; empty when complete.
  List<String> get missing => [
    if (name.trim().isEmpty) 'name',
    if (phone.trim().isEmpty) 'phone',
    if (addressLine.trim().isEmpty) 'street address',
    if (city.trim().isEmpty) 'city',
    if (postalCode.trim().isEmpty) 'postal code',
    if (country.trim().isEmpty) 'country',
  ];

  /// "1 Main St, Visalia, CA 93291, US".
  String get oneLine => [
    addressLine,
    city,
    [state, postalCode].where((s) => s.trim().isNotEmpty).join(' '),
    country,
  ].where((s) => s.trim().isNotEmpty).join(', ');
}

final class OrderLine {
  const OrderLine({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    this.slug,
    this.imageUrl,
  });

  final String name;
  final int quantity;
  final double unitPrice;
  final double lineTotal;
  final String? slug;
  final String? imageUrl;
}

final class ShopOrder {
  const ShopOrder({
    required this.uid,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.shipping,
    required this.total,
    required this.pointsUsed,
    required this.lines,
    this.address,
    this.placedAt,
  });

  final String uid;
  final String status;
  final String paymentStatus;
  final String paymentMethod;
  final double subtotal;
  final double discount;
  final double tax;
  final double shipping;
  final double total;
  final int pointsUsed;
  final List<OrderLine> lines;
  final ShippingAddress? address;
  final DateTime? placedAt;

  bool get isPaid => paymentStatus == 'paid';

  /// "Processing", "Shipped", ...
  String get statusLabel => switch (status) {
    'pending' => isPaid ? 'Processing' : 'Awaiting payment',
    'processing' => 'Processing',
    'shipped' => 'Shipped',
    'delivered' || 'completed' => 'Delivered',
    'cancelled' => 'Cancelled',
    'refunded' => 'Refunded',
    _ =>
      status.isEmpty
          ? 'Pending'
          : status[0].toUpperCase() + status.substring(1),
  };

  String get paymentLabel => switch (paymentMethod) {
    'points' => 'Points',
    'cash' => 'Cash',
    _ => 'Card',
  };

  String get dateLabel => placedAt == null
      ? ''
      : DateFormat('MMM d, yyyy · h:mm a').format(placedAt!);

  factory ShopOrder.fromJson(Map<String, dynamic> json) => ShopOrder(
    uid: json['uid']?.toString() ?? '',
    status: json['status']?.toString() ?? '',
    paymentStatus: json['payment_status']?.toString() ?? '',
    paymentMethod: json['payment_method']?.toString() ?? '',
    subtotal: _money(json['subtotal']),
    discount: _money(json['discount_amount']),
    tax: _money(json['tax_amount']),
    shipping: _money(json['shipping_amount']),
    total: _money(json['total']),
    pointsUsed: _int(json['points_used']),
    address: ShippingAddress.fromJson(json['shipping_address']),
    placedAt: DateTime.tryParse('${json['placed_at'] ?? ''}')?.toLocal(),
    lines: [
      for (final row in (json['items'] as List? ?? const []))
        if (row is Map)
          OrderLine(
            name: row['name']?.toString() ?? '',
            quantity: _int(row['quantity']),
            unitPrice: _money(row['unit_price']),
            lineTotal: _money(row['line_total']),
            slug: _text(row['slug']),
            imageUrl: _text(row['image_url']),
          ),
    ],
  );
}

/// What the server said after "Place order".
final class CheckoutStart {
  const CheckoutStart(
    this.order, {
    required this.requiresPayment,
    this.clientSecret,
    this.publishableKey,
  });

  final ShopOrder order;
  final bool requiresPayment;
  final String? clientSecret;
  final String? publishableKey;
}

final class OrderPage {
  const OrderPage(this.orders, {required this.hasMore});

  final List<ShopOrder> orders;
  final bool hasMore;
}

final class ShopApi {
  ShopApi._();
  static final ShopApi instance = ShopApi._();

  Future<ProductDetail> product(String slug) async {
    final response = await getHttp(Endpoints.shopItem(slug));
    final item = _data(response.data)['item'] as Map;
    return ProductDetail.fromJson(Map<String, dynamic>.from(item));
  }

  Future<Cart> cart() async =>
      Cart.fromJson(_data((await getHttp(Endpoints.cart())).data));

  Future<Cart> add(String sku, int quantity) async => Cart.fromJson(
    _data(
      (await postHttp(Endpoints.cartItems(), {
        'sku': sku,
        'quantity': quantity,
      })).data,
    ),
  );

  Future<Cart> setQuantity(String sku, int quantity) async => Cart.fromJson(
    _data(
      (await putHttp(Endpoints.cartItem(sku), {'quantity': quantity})).data,
    ),
  );

  Future<Cart> remove(String sku) async =>
      Cart.fromJson(_data((await deleteHttp(Endpoints.cartItem(sku))).data));

  /// Places the order for everything in the cart.
  Future<CheckoutStart> checkout({
    required String method,
    required bool usePoints,
    ShippingAddress? address,
    String? note,
  }) async {
    final response = await postHttp(Endpoints.checkout(), {
      'payment_method': method,
      'use_points': usePoints,
      'shipping_address': ?address?.toJson(),
      if ((note ?? '').trim().isNotEmpty) 'note': note!.trim(),
    });
    final data = _data(response.data);
    return CheckoutStart(
      ShopOrder.fromJson(Map<String, dynamic>.from(data['order'] as Map)),
      requiresPayment: data['requires_payment'] == true,
      clientSecret: _text(data['client_secret']),
      publishableKey: _text(data['publishable_key']),
    );
  }

  /// Asks the server to check the card payment with Stripe.
  Future<ShopOrder> confirmPayment(String uid) async => ShopOrder.fromJson(
    _data((await postHttp(Endpoints.confirmOrderPayment(uid))).data),
  );

  Future<OrderPage> orders({int page = 1}) async {
    final data = _data((await getHttp(Endpoints.orders(page: page))).data);
    final pagination = data['pagination'] as Map? ?? const {};
    return OrderPage(
      [
        for (final row in (data['orders'] as List? ?? const []))
          if (row is Map) ShopOrder.fromJson(Map<String, dynamic>.from(row)),
      ],
      hasMore: _int(pagination['current_page']) < _int(pagination['last_page']),
    );
  }

  Future<ShopOrder> order(String uid) async =>
      ShopOrder.fromJson(_data((await getHttp(Endpoints.order(uid))).data));

  /// Adds or removes the product from the wishlist; returns the new state.
  Future<bool> toggleWishlist(String slug) async {
    final response = await postHttp(Endpoints.makeWishList(slug));
    return _data(response.data)['is_wishlisted'] == true;
  }
}
