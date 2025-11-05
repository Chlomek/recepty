import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../screens/Recepty.dart';
import 'nakupni_seznam.dart';

class DetailReceptu extends StatefulWidget {
  static const routeName = '/detail-receptu';
  final Recipe recipe;

  const DetailReceptu({
    super.key,
    required this.recipe,
  });

  @override
  State<DetailReceptu> createState() => _DetailReceptuState();
}

class _DetailReceptuState extends State<DetailReceptu> {
  int _portions = 0;

  @override
  void initState() {
    super.initState();
    _portions = widget.recipe.portions;
  }

  void _updatePortions(int newPortions) {
    if (newPortions >= 1) {
      setState(() {
        _portions = newPortions;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Hero(
                tag: 'recipe-title-${widget.recipe.title}',
                child: Material(
                  color: Colors.transparent,
                  child: Text(
                    widget.recipe.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              background: Hero(
                tag: 'recipe-image-${widget.recipe.title}',
                child: widget.recipe.imageUrl != null
                    ? Image.network(
                        widget.recipe.imageUrl!,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        color: Theme.of(context).primaryColor,
                        child: Center(
                          child: Text(
                            widget.recipe.title[0],
                            style: const TextStyle(
                              fontSize: 48,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow(context),
                  const SizedBox(height: 24),
                  _buildIngredients(context),
                  const SizedBox(height: 24),
                  _buildInstructions(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildInfoItem(context, 'Kategorie', widget.recipe.category),
        _buildInfoItem(context, 'Čas', '${widget.recipe.time} min'),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: () => _updatePortions(_portions - 1),
              tooltip: 'Ubrat porci',
            ),
            _buildInfoItem(context, 'Porce', '$_portions'),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _updatePortions(_portions + 1),
              tooltip: 'Přidat porci',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoItem(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildIngredients(BuildContext context) {
    final scale = _portions / widget.recipe.portions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ingredience',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        ...widget.recipe.ingredients.map((ingredient) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                children: [
                  const Icon(Icons.circle, size: 8),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      ingredient.scale(scale).display(),
                    ),
                  ),
                ],
              ),
            )),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Přidat ingredience do nákupního seznamu'),
            onPressed: () async {
              final file = await getApplicationDocumentsDirectory();
              final shoppingListFile = File('${file.path}/shopping_list.json');
              
              // Load existing items
              List<ShoppingListItem> existingItems = [];
              if (await shoppingListFile.exists()) {
                final contents = await shoppingListFile.readAsString();
                final List<dynamic> itemsJson = json.decode(contents);
                existingItems = itemsJson
                    .map((item) => ShoppingListItem.fromJson(item))
                    .toList();
              }

              // Add scaled ingredients
              final scale = _portions / widget.recipe.portions;
              final scaledIngredients = widget.recipe.ingredients
                  .map((ingredient) => ingredient.scale(scale))
                  .map((ingredient) => ShoppingListItem(
                        name: ingredient.item,
                        amount: ingredient.amount,
                        unit: ingredient.unit,
                      ));

              // Merge with existing items
              for (final newItem in scaledIngredients) {
                final existingItemIndex = existingItems.indexWhere(
                  (item) => item.name == newItem.name && item.unit == newItem.unit,
                );

                if (existingItemIndex != -1) {
                  existingItems[existingItemIndex].merge(newItem);
                } else {
                  existingItems.add(newItem);
                }
              }

              // Save updated list
              final updatedJson = existingItems
                  .map((item) => item.toJson())
                  .toList();
              await shoppingListFile.writeAsString(json.encode(updatedJson));

              if (!mounted) return;
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Ingredience přidány do nákupního seznamu'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInstructions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Postup',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
  ...widget.recipe.instructions.asMap().entries.map((entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: Theme.of(context).primaryColor,
                    child: Text(
                      '${entry.key + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(entry.value)),
                ],
              ),
            )),
      ],
    );
  }


}
