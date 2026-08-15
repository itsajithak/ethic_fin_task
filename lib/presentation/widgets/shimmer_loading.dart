import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ethich_finc_task/core/theme/app_theme.dart';

class ShimmerContainer extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const ShimmerContainer({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppTheme.cardColor,
      highlightColor: AppTheme.borderColor.withOpacity(0.5),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: borderRadius ?? BorderRadius.circular(8),
        ),
      ),
    );
  }
}

class ShimmerUserProfile extends StatelessWidget {
  const ShimmerUserProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardColor.withOpacity(0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor.withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const ShimmerContainer(
                  width: 70,
                  height: 70,
                  borderRadius: BorderRadius.all(Radius.circular(35)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerContainer(
                        width: MediaQuery.of(context).size.width * 0.4,
                        height: 20,
                      ),
                      const SizedBox(height: 8),
                      ShimmerContainer(
                        width: MediaQuery.of(context).size.width * 0.3,
                        height: 14,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ShimmerContainer(
              width: MediaQuery.of(context).size.width * 0.8,
              height: 14,
            ),
            const SizedBox(height: 8),
            ShimmerContainer(
              width: MediaQuery.of(context).size.width * 0.6,
              height: 14,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(
                3,
                (index) => Column(
                  children: [
                    const ShimmerContainer(width: 40, height: 16),
                    const SizedBox(height: 8),
                    ShimmerContainer(
                      width: MediaQuery.of(context).size.width * 0.15,
                      height: 12,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ShimmerRepoList extends StatelessWidget {
  const ShimmerRepoList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 5,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardColor.withOpacity(0.4),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderColor.withOpacity(0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ShimmerContainer(
                    width: MediaQuery.of(context).size.width * 0.4,
                    height: 18,
                  ),
                  const ShimmerContainer(width: 50, height: 16),
                ],
              ),
              const SizedBox(height: 8),
              ShimmerContainer(
                width: MediaQuery.of(context).size.width * 0.8,
                height: 14,
              ),
              const SizedBox(height: 8),
              ShimmerContainer(
                width: MediaQuery.of(context).size.width * 0.6,
                height: 14,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const ShimmerContainer(width: 60, height: 12),
                  const SizedBox(width: 16),
                  const ShimmerContainer(width: 100, height: 12),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
