import 'package:aarongonzales01/features/user/shop/data/shop_api.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> variant(String size, String color, {int stock = 5}) => {
  'sku': 'TEE-$size-$color',
  'regular_price': size == 'L' ? '32.00' : '30.00',
  'sale_price': null,
  'points_price': 300,
  'available_quantity': stock,
  'in_stock': stock > 0,
  'attribute_values': {'Size': size, 'Color': color},
};

ProductDetail tee() => ProductDetail.fromJson({
  'slug': 'finisher-tee',
  'name': 'Finisher Tee',
  'description': '<p>Soft &amp; light.</p>',
  'category': {'name': 'Race Gear', 'slug': 'gear'},
  'is_wishlisted': true,
  'attributes': [
    {
      'name': 'Size',
      'values': ['S', 'M', 'L'],
      'metadata': {},
    },
    {
      'name': 'Color',
      'values': ['Black', 'Blue'],
      'metadata': {'Black': '#18181B', 'Blue': '#3B82F6'},
    },
  ],
  'variations': [
    for (final s in ['S', 'M', 'L'])
      for (final c in ['Black', 'Blue'])
        variant(s, c, stock: s == 'L' && c == 'Blue' ? 0 : 5),
  ],
});

void main() {
  test('reads a product with its choices', () {
    final p = tee();
    expect(p.description, 'Soft & light.');
    expect(p.category, 'Race Gear');
    expect(p.isWishlisted, isTrue);
    expect(p.options.map((o) => o.name), ['Size', 'Color']);
    expect(p.options[1].isColor, isTrue);
    expect(p.inStock, isTrue);
  });

  test('finds the variant for a full choice only', () {
    final p = tee();
    expect(p.variantFor({'Size': 'M'}), isNull);
    final v = p.variantFor({'Size': 'L', 'Color': 'Black'})!;
    expect(v.sku, 'TEE-L-Black');
    expect(v.price, 32);
    expect(p.firstChoice(), {'Size': 'S', 'Color': 'Black'});
  });

  test('a sold-out combination cannot be chosen', () {
    final p = tee();
    final color = p.options[1];
    expect(p.canChoose(color, 'Blue', {'Size': 'L'}), isFalse);
    expect(p.canChoose(color, 'Blue', {'Size': 'M'}), isTrue);
    expect(p.canChoose(p.options[0], 'L', {'Color': 'Black'}), isTrue);
    expect(p.canChoose(p.options[0], 'L', {'Color': 'Blue'}), isFalse);
  });

  test('a simple product has one variant and no choices', () {
    final p = ProductDetail.fromJson({
      'slug': 'cap',
      'name': 'Cap',
      'attributes': [],
      'variations': [
        {
          'sku': 'CAP',
          'regular_price': '20.00',
          'sale_price': '15.00',
          'points_price': 200,
          'available_quantity': null,
          'in_stock': true,
        },
      ],
    });
    final v = p.variantFor({})!;
    expect(v.price, 15);
    expect(v.onSale, isTrue);
    expect(v.available, isNull);
  });

  test('reads the cart totals and payment options', () {
    final cart = Cart.fromJson({
      'items': [
        {
          'sku': 'TEE-M-Black',
          'slug': 'finisher-tee',
          'name': 'Finisher Tee',
          'final_price': '30.00',
          'points_price': 300,
          'quantity': 2,
          'available_quantity': 5,
          'is_available': true,
          'attributes': {'Size': 'M', 'Color': 'Black'},
        },
      ],
      'order_info': {
        'sub_total_amount': '60.00',
        'discount_amount': '0.00',
        'total_tax_amount': '0.00',
        'total_shipping_fee_amount': '5.00',
        'grand_total_amount': '65.00',
        'point_discount_available': '60.00',
        'points_for_discount': 600,
        'grand_total_with_points': '5.00',
        'total_points_price': 600,
      },
      'points_balance': 1000,
      'payment_options': {
        'card': true,
        'points': true,
        'points_affordable': true,
      },
      'needs_address': true,
    });
    expect(cart.count, 2);
    expect(cart.total, 65);
    expect(cart.totalWithPoints, 5);
    expect(cart.lines.single.optionsLabel, 'M · Black');
    expect(cart.lines.single.canAddOne, isTrue);
    expect(cart.pointsAffordable, isTrue);
  });

  test('lists what is missing from an address', () {
    const empty = ShippingAddress(
      name: 'Pat',
      phone: '',
      addressLine: '1 Main St',
      city: 'Visalia',
      state: '',
      postalCode: '',
      country: 'US',
    );
    expect(empty.missing, ['phone', 'postal code']);
    expect(empty.oneLine, '1 Main St, Visalia, US');
    expect(empty.toJson()['state'], '');
  });

  test('labels an order for the buyer', () {
    final order = ShopOrder.fromJson({
      'uid': 'ORD-1',
      'status': 'processing',
      'payment_status': 'paid',
      'payment_method': 'points',
      'total': '0.00',
      'points_used': 900,
      'placed_at': '2026-12-24T10:00:00Z',
      'items': [
        {
          'name': 'Finisher Tee (M, Blue)',
          'quantity': 3,
          'unit_price': '30.00',
          'line_total': '90.00',
        },
      ],
    });
    expect(order.statusLabel, 'Processing');
    expect(order.paymentLabel, 'Points');
    expect(order.isPaid, isTrue);
    expect(shopPoints(order.pointsUsed), '900 pts');
    expect(shopMoney(1250.5), '\$1,250.50');
  });
}
