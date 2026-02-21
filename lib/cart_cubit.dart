import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';

class CartState {
  final List<Map<String, dynamic>> products;
  final List<Map<String, dynamic>> cartItems;
  final bool isLoading;

  CartState({required this.products, required this.cartItems, this.isLoading = false});
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartState(products: [], cartItems: [], isLoading: true));

  final Dio _dio = Dio();

  void fetchProducts() async {
    try {
      final response = await _dio.get('https://dummyjson.com/products');
      if (response.statusCode == 200) {
        List<dynamic> data = response.data['products'];
        List<Map<String, dynamic>> mappedProducts = data.map((item) => {
          'id': item['id'],
          'name': item['title'],
          'price': item['price'].toString(),
          'image': item['thumbnail'],
          'rating': item['rating'].toString(),
          'reviews': item['stock'].toString(),
        }).toList();
        emit(CartState(products: mappedProducts, cartItems: state.cartItems, isLoading: false));
      }
    } catch (e) {
      emit(CartState(products: [], cartItems: state.cartItems, isLoading: false));
    }
  }

  void addToCart(Map<String, dynamic> product) {
    final currentCart = List<Map<String, dynamic>>.from(state.cartItems);
    final index = currentCart.indexWhere((item) => item['id'] == product['id']);

    if (index != -1) {
      currentCart[index]['quantity'] += 1;
    } else {
      Map<String, dynamic> newItem = Map.from(product);
      newItem['quantity'] = 1;
      currentCart.add(newItem);
    }
    emit(CartState(products: state.products, cartItems: currentCart));
  }

  void updateQuantity(int productId, bool isIncrement) {
    final currentCart = state.cartItems.map((item) {
      if (item['id'] == productId) {
        final newQty = isIncrement ? item['quantity'] + 1 : item['quantity'] - 1;
        return newQty > 0 ? {...item, 'quantity': newQty} : item;
      }
      return item;
    }).toList();

    if (!isIncrement) {
      final item = state.cartItems.firstWhere((e) => e['id'] == productId);
      if (item['quantity'] == 1) {
        currentCart.removeWhere((e) => e['id'] == productId);
      }
    }
    emit(CartState(products: state.products, cartItems: currentCart));
  }

  void removeFromCart(int index) {
    final currentCart = List<Map<String, dynamic>>.from(state.cartItems);
    currentCart.removeAt(index);
    emit(CartState(products: state.products, cartItems: currentCart));
  }
}