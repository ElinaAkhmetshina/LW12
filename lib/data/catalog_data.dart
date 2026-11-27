import 'package:flutter/material.dart';
import '../models/product.dart';

const List<Product> catalogProducts = [
  Product(id: 'p1', name: 'Latte', category: 'Milk Coffee', price: 1200, icon: Icons.coffee),
  Product(id: 'p2', name: 'Americano', category: 'Black Coffee', price: 650, icon: Icons.local_cafe),
  Product(id: 'p3', name: 'Cappuccino', category: 'Milk Coffee', price: 1100, icon: Icons.coffee_maker),
  Product(id: 'p4', name: 'Mocha', category: 'Milk Coffee', price: 1300, icon: Icons.emoji_food_beverage),
  Product(id: 'p5', name: 'Affogato', category: 'Dessert', price: 1500, icon: Icons.icecream),
  Product(id: 'p6', name: 'Croissant', category: 'Bakery', price: 800, icon: Icons.bakery_dining),
  Product(id: 'p7', name: 'Cheesecake', category: 'Dessert', price: 1400, icon: Icons.cake),
  Product(id: 'p8', name: 'Cookie', category: 'Bakery', price: 450, icon: Icons.cookie),
  Product(id: 'p9', name: 'Lemonade', category: 'Cold Drinks', price: 900, icon: Icons.local_drink),
];
