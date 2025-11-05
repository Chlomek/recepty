import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class ShoppingListItem {
  final String name;
  double amount;
  String unit;

  ShoppingListItem({
    required this.name,
    required this.amount,
    this.unit = 'ks',
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'amount': amount,
    'unit': unit,
  };

  factory ShoppingListItem.fromJson(Map<String, dynamic> json) {
    return ShoppingListItem(
      name: json['name'],
      amount: json['amount'],
      unit: json['unit'] ?? 'ks',
    );
  }

  void incrementAmount() {
    amount += 1;
  }

  void decrementAmount() {
    if (amount > 0) {
      amount -= 1;
    }
  }

  // Merge with another item if it has the same name and unit
  void merge(ShoppingListItem other) {
    if (other.name == name && other.unit == unit) {
      amount += other.amount;
    }
  }
}

class NakupniSeznam extends StatefulWidget {
  static const routeName = '/nakupni-seznam';

  const NakupniSeznam({super.key});

  @override
  State<NakupniSeznam> createState() => _NakupniSeznamState();
}

class _NakupniSeznamState extends State<NakupniSeznam> {
  final List<ShoppingListItem> _items = [];
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _unitController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  Future<File> get _localFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/shopping_list.json');
  }

  Future<void> _loadItems() async {
    try {
      final file = await _localFile;
      if (!await file.exists()) {
        return;
      }
      
      final String contents = await file.readAsString();
      final List<dynamic> itemsJson = json.decode(contents);
      
      setState(() {
        _items.clear();
        for (final itemJson in itemsJson) {
          final item = ShoppingListItem.fromJson(itemJson);
          _items.add(item);
        }
      });
    } catch (e) {
      // Handle error or initialize with empty list
      print('Error loading items: $e');
    }
  }

  Future<void> _saveItems() async {
    try {
      final file = await _localFile;
      final itemsJson = _items.map((item) => item.toJson()).toList();
      await file.writeAsString(json.encode(itemsJson));
    } catch (e) {
      print('Error saving items: $e');
    }
  }

  Future<void> _addItem(ShoppingListItem item) async {
    setState(() {
      _items.add(item);
    });
    await _saveItems();
  }

  Future<void> _removeItem(int index) async {
    setState(() {
      _items.removeAt(index);
    });
    await _saveItems();
  }

  Future<void> _updateAmount(int index, bool increment) async {
    setState(() {
      if (increment) {
        _items[index].incrementAmount();
      } else {
        _items[index].decrementAmount();
      }
    });
    await _saveItems();
  }

  void _showAddItemDialog() {
    _nameController.clear();
    _amountController.clear();
    _unitController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Přidat položku'),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Název*',
                  hintText: 'Zadejte název položky',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Název je povinný';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Množství*',
                  hintText: 'Zadejte množství',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Množství je povinné';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'Množství musí být číslo větší než 0';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _unitController,
                decoration: const InputDecoration(
                  labelText: 'Jednotka',
                  hintText: 'Zadejte jednotku (volitelné)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Zrušit'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                final item = ShoppingListItem(
                  name: _nameController.text,
                  amount: double.parse(_amountController.text),
                  unit: _unitController.text.isNotEmpty ? _unitController.text : 'ks',
                );
                _addItem(item);
                Navigator.of(context).pop();
              }
            },
            child: const Text('Přidat'),
          ),
        ],
      ),
    );
  }

  Future<void> _showClearConfirmationDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vymazat seznam'),
        content: const Text('Opravdu chcete vymazat celý nákupní seznam?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Zrušit'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Vymazat'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _items.clear();
      });
      await _saveItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nákupní seznam'),
        centerTitle: true,
        actions: [
          if (_items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _showClearConfirmationDialog,
              tooltip: 'Vymazat vše',
            ),
        ],
      ),
      body: _items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Theme.of(context).disabledColor,
                  ),
                  const SizedBox(height: 16),
                  const Text('Seznam je prázdný'),
                  const SizedBox(height: 8),
                  Text(
                    'Přidejte položky z detailu receptu\nnebo ručně tlačítkem níže',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return Dismissible(
                  key: Key(item.name + index.toString()),
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16.0),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                    ),
                  ),
                  direction: DismissDirection.endToStart,
                  onDismissed: (direction) => _removeItem(index),
                  child: ListTile(
                    title: Text(item.name),
                    subtitle: Text('${item.amount} ${item.unit}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () => _updateAmount(index, false),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => _updateAmount(index, true),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddItemDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
