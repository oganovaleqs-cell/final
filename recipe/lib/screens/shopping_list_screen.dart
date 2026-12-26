import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shopping_list_provider.dart';

class ShoppingListScreen extends StatelessWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingListProvider>();
    final items = provider.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Գնումների ցուցակ'),
        actions: [
          if (provider.hasBoughtItems)
            TextButton.icon(
              onPressed: () => provider.clearBought(),
              icon: const Icon(Icons.cleaning_services_outlined, size: 18),
              label: const Text('Մաքրել գնվածները'),
            ),
        ],
      ),
      body: items.isEmpty
          ? const Center(
              child: Text(
                'Գնումների ցուցակը դատարկ է',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Dismissible(
                  key: ValueKey('${item.name}_$index'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) async {
                    final removedIndex = await provider.removeItem(item);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('«${item.name}»-ը ջնջվեց'),
                        action: SnackBarAction(
                          label: 'Չեղարկել',
                          onPressed: () {
                            provider.restoreItem(removedIndex, item);
                          },
                        ),
                      ),
                    );
                  },
                  child: CheckboxListTile(
                    value: item.isBought,
                    onChanged: (_) => provider.toggleBought(item),
                    title: Text(
                      item.name,
                      style: TextStyle(
                        decoration: item.isBought
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: item.isBought ? Colors.grey : null,
                      ),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                );
              },
            ),
    );
  }
}