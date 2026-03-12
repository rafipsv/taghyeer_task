import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taghyeer_task/app/controllers/product_controller.dart';
import 'package:taghyeer_task/presentation/widgets/common/empty_widget.dart';
import 'package:taghyeer_task/presentation/widgets/common/error_widget.dart';
import 'package:taghyeer_task/presentation/widgets/common/loading_indicator.dart';
import 'package:taghyeer_task/presentation/widgets/common/loading_shimmer.dart';
import 'package:taghyeer_task/presentation/widgets/products/product_card.dart';

class ProductsScreen extends GetView<ProductController> {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.isLoading && controller.products.isEmpty) {
          return const LoadingShimmer(
            itemCount: 6,
            height: 120,
            padding: EdgeInsets.all(16),
          );
        }

        if (controller.errorMessage.isNotEmpty && controller.products.isEmpty) {
          return ErrorWidgetDisplay(
            message: controller.errorMessage,
            onRetry: controller.retry,
          );
        }

        if (controller.products.isEmpty) {
          return EmptyWidget(
            title: 'No products available',
            message: 'There are currently no products to display.',
            icon: Icons.inventory_2_outlined,
            onRefresh: controller.loadProducts,
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refreshProducts,
          child: NotificationListener<ScrollNotification>(
            onNotification: (scrollInfo) {
              if (scrollInfo.metrics.pixels ==
                  scrollInfo.metrics.maxScrollExtent) {
                controller.loadMoreProducts();
              }
              return false;
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.products.length +
                  (controller.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == controller.products.length) {
                  return LoadingIndicator(
                    size: 24,
                    color: Theme.of(context).colorScheme.primary,
                  );
                }
                final product = controller.products[index];
                return ProductCard(product: product);
              },
            ),
          ),
        );
      }),
    );
  }
}
