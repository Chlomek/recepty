import 'package:flutter/material.dart';

class ReceptCard extends StatelessWidget {
	final String title;
	final String subtitle;
	final String? imageUrl;
	final VoidCallback? onTap;

	const ReceptCard({super.key, required this.title, required this.subtitle, this.imageUrl, this.onTap});

	@override
	Widget build(BuildContext context) {
		return Card(
			margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
			child: ListTile(
				onTap: onTap,
        leading: Hero(
          tag: 'recipe-image-$title',
          child: imageUrl != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(6.0),
                  child: Image.network(
                    imageUrl!,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  ),
                )
              : CircleAvatar(
                  child: Text(title.isNotEmpty ? title[0] : '?'),
                ),
        ),
        title: Hero(
          tag: 'recipe-title-$title',
          child: Material(
            color: Colors.transparent,
            child: Text(title),
          ),
        ),
				subtitle: Text(subtitle),
				trailing: const Icon(Icons.chevron_right),
			),
		);
	}
}

