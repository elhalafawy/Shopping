import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/cart_cubit.dart';

class CartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        double total = state.cartItems.fold(
          0,
          (sum, item) => sum + (double.parse(item['price']) * item['quantity']),
        );

        return Scaffold(
          backgroundColor: const Color(0xFFF9F9F9),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: Color(0xFF004AAC),
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'My Cart',
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: Color(0xFF2F2F2F),
              ),
            ),
          ),
          body: state.cartItems.isEmpty
              ? const Center(child: Text('Your cart is empty'))
              : Column(
                  children: [
                    Container(
                      width: 343,
                      height: 128,
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _row(
                            'Items Total',
                            'EGP ${total.toStringAsFixed(0)}',
                          ),
                          _row('Shipping Fee', 'Free', isGreen: true),
                          const Divider(color: Color(0xFFF4F4F4)),
                          _row(
                            'Total',
                            'EGP ${total.toStringAsFixed(0)}',
                            isBold: true,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.cartItems.length,
                        itemBuilder: (context, index) {
                          final item = state.cartItems[index];
                          return Container(
                            height: 127,
                            margin: const EdgeInsets.only(bottom: 11),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 93,
                                  height: 93,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F4F6),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Image.network(
                                    item['image'],
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            item['name'].split(' ')[0],
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () => context
                                                .read<CartCubit>()
                                                .removeFromCart(index),
                                            child: const Icon(
                                              Icons.delete_outline,
                                              color: Color(0xFFFF4C4C),
                                              size: 22,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        item['name'],
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Color(0xFF7E7E7E),
                                          fontSize: 12,
                                        ),
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'EGP ${item['price']}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Container(
                                            width: 74,
                                            height: 32,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF8F8F8),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              children: [
                                                _step(
                                                  Icons.remove,
                                                  () => context
                                                      .read<CartCubit>()
                                                      .updateQuantity(
                                                        item['id'],
                                                        false,
                                                      ),
                                                ),
                                                Text(
                                                  '${item['quantity']}',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                _step(
                                                  Icons.add,
                                                  () => context
                                                      .read<CartCubit>()
                                                      .updateQuantity(
                                                        item['id'],
                                                        true,
                                                      ),
                                                  isBlue: true,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                      color: Colors.white,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF004AAC),
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {},
                        child: const Text(
                          'Checkout',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _row(String l, String v, {bool isBold = false, bool isGreen = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          l,
          style: TextStyle(
            color: isBold ? const Color(0xFF2F2F2F) : const Color(0xFF7E7E7E),
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          v,
          style: TextStyle(
            color: isGreen ? const Color(0xFF27AE60) : const Color(0xFF2F2F2F),
            fontSize: 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _step(IconData i, VoidCallback t, {bool isBlue = false}) {
    return InkWell(
      onTap: t,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: isBlue ? const Color(0xFF004AAC) : const Color(0xFFEBEBEB),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(i, size: 12, color: isBlue ? Colors.white : Colors.black),
      ),
    );
  }
}
