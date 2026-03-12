import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taghyeer_task/app/controllers/post_controller.dart';
import 'package:taghyeer_task/presentation/widgets/common/empty_widget.dart';
import 'package:taghyeer_task/presentation/widgets/common/error_widget.dart';
import 'package:taghyeer_task/presentation/widgets/common/loading_indicator.dart';
import 'package:taghyeer_task/presentation/widgets/common/loading_shimmer.dart';
import 'package:taghyeer_task/presentation/widgets/posts/post_card.dart';

class PostsScreen extends GetView<PostController> {
  const PostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.isLoading && controller.posts.isEmpty) {
          return const LoadingShimmer(
            itemCount: 6,
            height: 150,
            padding: EdgeInsets.all(16),
          );
        }

        if (controller.errorMessage.isNotEmpty && controller.posts.isEmpty) {
          return ErrorWidgetDisplay(
            message: controller.errorMessage,
            onRetry: controller.retry,
          );
        }

        if (controller.posts.isEmpty) {
          return EmptyWidget(
            title: 'No posts available',
            message: 'There are currently no posts to display.',
            icon: Icons.article_outlined,
            onRefresh: controller.loadPosts,
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refreshPosts,
          child: NotificationListener<ScrollNotification>(
            onNotification: (scrollInfo) {
              if (scrollInfo.metrics.pixels ==
                  scrollInfo.metrics.maxScrollExtent) {
                controller.loadMorePosts();
              }
              return false;
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount:
                  controller.posts.length + (controller.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == controller.posts.length) {
                  return LoadingIndicator(
                    size: 24,
                    color: Theme.of(context).colorScheme.primary,
                  );
                }
                final post = controller.posts[index];
                return PostCard(post: post);
              },
            ),
          ),
        );
      }),
    );
  }
}
