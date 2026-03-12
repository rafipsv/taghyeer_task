import 'package:get/get.dart';
import 'package:taghyeer_task/core/constants/app_constants.dart';
import 'package:taghyeer_task/domain/entities/post.dart';
import 'package:taghyeer_task/domain/usecases/get_posts_usecase.dart';

class PostController extends GetxController {
  final GetPostsUseCase _getPostsUseCase;

  PostController(this._getPostsUseCase);

  // Observable variables
  final _posts = <Post>[].obs;
  final _isLoading = false.obs;
  final _isLoadingMore = false.obs;
  final _errorMessage = ''.obs;
  final _hasMore = true.obs;
  final _currentSkip = 0.obs;

  // Getters
  List<Post> get posts => _posts;
  bool get isLoading => _isLoading.value;
  bool get isLoadingMore => _isLoadingMore.value;
  String get errorMessage => _errorMessage.value;
  bool get hasMore => _hasMore.value;

  @override
  void onInit() {
    super.onInit();
    loadPosts();
  }

  Future<void> loadPosts() async {
    _isLoading.value = true;
    _errorMessage.value = '';
    _currentSkip.value = 0;
    _hasMore.value = true;

    final result = await _getPostsUseCase(
      limit: AppConstants.defaultLimit,
      skip: AppConstants.initialSkip,
    );

    result.fold(
      (failure) {
        _errorMessage.value = failure.message;
        _isLoading.value = false;
      },
      (posts) {
        _posts.value = posts;
        _currentSkip.value = AppConstants.defaultLimit;
        _hasMore.value = posts.length >= AppConstants.defaultLimit;
        _isLoading.value = false;
      },
    );
  }

  Future<void> loadMorePosts() async {
    if (_isLoadingMore.value || !_hasMore.value) return;

    _isLoadingMore.value = true;

    final result = await _getPostsUseCase(
      limit: AppConstants.defaultLimit,
      skip: _currentSkip.value,
    );

    result.fold(
      (failure) {
        _errorMessage.value = failure.message;
        _isLoadingMore.value = false;
      },
      (newPosts) {
        _posts.addAll(newPosts);
        _currentSkip.value += AppConstants.defaultLimit;
        _hasMore.value = newPosts.length >= AppConstants.defaultLimit;
        _isLoadingMore.value = false;
      },
    );
  }

  Future<void> refreshPosts() async {
    _posts.clear();
    await loadPosts();
  }

  void retry() {
    if (_posts.isEmpty) {
      loadPosts();
    } else {
      loadMorePosts();
    }
  }
}
