import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_event.dart';
import '../cubits/auth/auth_cubit.dart';
import '../cubits/auth/auth_state.dart';
import '../data/catalog_data.dart';
import '../widgets/cart_badge_button.dart';
import 'login_screen.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  void _logout(BuildContext context) {
    context.read<CartBloc>().add(const ClearCartEvent());
    context.read<AuthCubit>().logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final authState = context.read<AuthCubit>().state;
    final username = authState is AuthSuccess ? authState.username : 'Guest';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Catalog'),
            Text('Hello, $username!', style: const TextStyle(fontSize: 13)),
          ],
        ),
        actions: [
          const CartBadgeButton(),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: catalogProducts.length,
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 80),
        itemBuilder: (context, index) {
          final product = catalogProducts[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            leading: CircleAvatar(
              radius: 26,
              backgroundColor: scheme.primaryContainer,
              child: Icon(product.icon, color: scheme.onPrimaryContainer),
            ),
            title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${product.category} • ${product.formattedPrice}'),
            trailing: FilledButton.tonalIcon(
              onPressed: () {
                context.read<CartBloc>().add(AddProductEvent(product));
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(milliseconds: 900),
                    content: Text('${product.name} added to cart'),
                  ));
              },
              icon: const Icon(Icons.add_shopping_cart, size: 18),
              label: const Text('Add'),
            ),
          );
        },
      ),
    );
  }
}
