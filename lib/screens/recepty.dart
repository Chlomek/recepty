import 'dart:convert';
import 'package:flutter/material.dart';
import '../widgets/recept_card.dart';
import 'detail_receptu.dart';

class ReceptyScreen extends StatefulWidget {
	static const routeName = '/recepty';

	const ReceptyScreen({super.key});

	@override
	State<ReceptyScreen> createState() => _ReceptyScreenState();
}

class Ingredient {
  final double amount;
  final String unit;
  final String item;

  Ingredient({required this.amount, required this.unit, required this.item});

  // Scales the amount by a factor
  Ingredient scale(double factor) => Ingredient(
    amount: amount * factor,
    unit: unit,
    item: item,
  );

  // Returns a display string
  String display() {
    final amt = amount == amount.roundToDouble() ? amount.round().toString() : amount.toStringAsFixed(2);
    return '$amt $unit $item';
  }

  // Parses a string like '2 lžíce oleje' or '500ml vody'
  static Ingredient parse(String input) {
    final regex = RegExp(r'^(\d+[\.,]?\d*)\s*([a-zA-Zěščřžýáíéůúňďť]+)?\s*(.+)$');
    final match = regex.firstMatch(input.trim());
    if (match != null) {
      final amount = double.tryParse(match.group(1)!.replaceAll(',', '.')) ?? 1.0;
      final unit = match.group(2) ?? '';
      final item = match.group(3)?.trim() ?? '';
      return Ingredient(amount: amount, unit: unit, item: item);
    }
    // fallback: treat whole string as item
    return Ingredient(amount: 1, unit: '', item: input.trim());
  }
}

class _ReceptyScreenState extends State<ReceptyScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Recipe> _allRecipes = [];
  late List<Recipe> _filteredRecipes;
  String? _selectedCategory;

  Future<void> _loadRecipes() async {
    final String jsonString = await DefaultAssetBundle.of(context).loadString('assets/seznam_receptu.json');
    final List<dynamic> jsonList = json.decode(jsonString);
    setState(() {
      _allRecipes = jsonList.map((json) => Recipe.fromJson(json)).toList();
      _filteredRecipes = List<Recipe>.from(_allRecipes);
    });
  }

  @override
  void initState() {
    super.initState();
    _filteredRecipes = [];
    _searchController.addListener(_onSearchChanged);
    _loadRecipes();
  }

	@override
	void dispose() {
		_searchController.removeListener(_onSearchChanged);
		_searchController.dispose();
		super.dispose();
	}

  void _filterRecipes() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _filteredRecipes = _allRecipes.where((r) {
        final matchesSearch = query.isEmpty ||
            r.title.toLowerCase().contains(query) ||
            r.description.toLowerCase().contains(query);
        final matchesCategory =
            _selectedCategory == null || r.category == _selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  void _onSearchChanged() {
    _filterRecipes();
  }

  Set<String> get _categories => _allRecipes.map((r) => r.category).toSet();

  void _selectCategory(String? category) {
    setState(() {
      _selectedCategory = _selectedCategory == category ? null : category;
    });
    _filterRecipes();
  }

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(
				title: const Text('Recepty'),
				centerTitle: true,
			),
			body: Column(
				children: [
					Padding(
						padding: const EdgeInsets.all(16.0),
						child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Hledat recepty',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: FilterChip(
                          label: const Text('Vše'),
                          selected: _selectedCategory == null,
                          onSelected: (_) => _selectCategory(null),
                        ),
                      ),
                      ..._categories.map((category) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: FilterChip(
                          label: Text(category),
                          selected: category == _selectedCategory,
                          onSelected: (_) => _selectCategory(category),
                        ),
                      )),
                    ],
                  ),
                ),
              ],
            ),
					),
          Expanded(
            child: _allRecipes.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _filteredRecipes.isEmpty
                    ? const Center(child: Text('Zkuste upravit vyhledávání'))
                    : ListView.builder(
                        itemCount: _filteredRecipes.length,
                        itemBuilder: (context, index) {
                          final r = _filteredRecipes[index];
                          return ReceptCard(
                            title: r.title,
                            subtitle: r.description,
                            imageUrl: r.imageUrl,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => DetailReceptu(recipe: r),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
				],
			),
		);
	}
}

class Recipe {
  final String title;
  final String category;
  final int time;
  final int portions;
  final List<Ingredient> ingredients;
  final List<String> instructions;
  final String? imageUrl;

  const Recipe({
    required this.title,
    required this.category,
    required this.time,
    required this.portions,
    required this.ingredients,
    required this.instructions,
    this.imageUrl,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      title: json['title'] as String,
      category: json['category'] as String,
      time: json['time'] as int,
      portions: json['portions'] as int,
      ingredients: (json['ingredients'] as List<dynamic>).map((e) => Ingredient.parse(e as String)).toList(),
      instructions: List<String>.from(json['instructions']),
      imageUrl: json['imageUrl'] as String?,
    );
  }

  String get description => '$category • $time min • $portions porce';
}


