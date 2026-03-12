import 'package:get/get.dart';
import 'package:taghyeer_task/core/constants/app_constants.dart';
import 'package:taghyeer_task/domain/entities/product.dart';
import 'package:taghyeer_task/domain/usecases/get_products_usecase.dart';

class ProductController extends GetxController {
  final GetProductsUseCase _getProductsUseCase;

  ProductController(this._getProductsUseCase);

  // Observable variables
  final _products = <Product>[].obs;
  final _isLoading = false.obs;
  final _isLoadingMore = false.obs;
  final _errorMessage = ''.obs;
  final _hasMore = true.obs;
  final _currentSkip = 0.obs;

  // Getters
  List<Product> get products => _products;
  bool get isLoading => _isLoading.value;
  bool get isLoadingMore => _isLoadingMore.value;
  String get errorMessage => _errorMessage.value;
  bool get hasMore => _hasMore.value;

  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }

  Future<void> loadProducts() async {
    _isLoading.value = true;
    _errorMessage.value = '';
    _currentSkip.value = 0;
    _hasMore.value = true;

    final result = await _getProductsUseCase(
      limit: AppConstants.defaultLimit,
      skip: AppConstants.initialSkip,
    );

    result.fold(
      (failure) {
        _errorMessage.value = failure.message;
        _isLoading.value = false;
      },
      (products) {
        _products.value = products;
        _currentSkip.value = AppConstants.defaultLimit;
        _hasMore.value = products.length >= AppConstants.defaultLimit;
        _isLoading.value = false;
      },
    );
  }

  Future<void> loadMoreProducts() async {
    if (_isLoadingMore.value || !_hasMore.value) return;

    _isLoadingMore.value = true;

    final result = await _getProductsUseCase(
      limit: AppConstants.defaultLimit,
      skip: _currentSkip.value,
    );

    result.fold(
      (failure) {
        _errorMessage.value = failure.message;
        _isLoadingMore.value = false;
      },
      (newProducts) {
        _products.addAll(newProducts);
        _currentSkip.value += AppConstants.defaultLimit;
        _hasMore.value = newProducts.length >= AppConstants.defaultLimit;
        _isLoadingMore.value = false;
      },
    );
  }

  Future<void> refreshProducts() async {
    _products.clear();
    await loadProducts();
  }

  void retry() {
    if (_products.isEmpty) {
      loadProducts();
    } else {
      loadMoreProducts();
    }
  }
}
