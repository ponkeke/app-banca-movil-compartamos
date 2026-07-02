import 'package:flutter/material.dart';
import 'custom_card.dart';
import 'skeleton_loader.dart';

class SkeletonCard extends StatelessWidget {
  final int lines;
  const SkeletonCard({super.key, this.lines = 3});

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(lines, (i) => Padding(
          padding: EdgeInsets.only(bottom: i < lines - 1 ? 12 : 0),
          child: SkeletonLoader(
            height: i == 0 ? 22 : 14,
            width: i == 0 ? 0.6 : i == 1 ? 0.8 : 0.4,
          ),
        )),
      ),
    );
  }
}

class LoadingCards extends StatelessWidget {
  final int count;
  const LoadingCards({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      itemCount: count,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => const SkeletonCard(),
    );
  }
}
