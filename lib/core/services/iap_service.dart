import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';

import '../../features/subscription/models/subscription_model.dart';

class IAPService {
  static final IAPService instance = IAPService._internal();
  factory IAPService() => instance;
  IAPService._internal();

  final InAppPurchase _iap = InAppPurchase.instance;
  final StreamController<List<PurchaseDetails>> _purchaseUpdatedController =
      StreamController<List<PurchaseDetails>>.broadcast();

  Stream<List<PurchaseDetails>> get purchaseUpdated =>
      _purchaseUpdatedController.stream;

  bool _isAvailable = false;
  bool get isAvailable => _isAvailable;

  // Google Play Store Subscription Product ID'leri
  // Bu ID'ler Google Play Console'da subscription olarak tanımlanmalıdır
  // Google Play Console > Uygulamanız > Ürünler > Abonelikler
  static const String premiumMonthlyId = 'premium_monthly';
  static const String premiumPlusMonthlyId = 'premium_plus_monthly';

  // Ürün ID'leri - Google Play Console ve App Store Connect'te tanımlanmalı
  static const Set<String> _productIds = {
    premiumMonthlyId, // Premium aylık abonelik - 199,99₺
    premiumPlusMonthlyId, // Premium Plus aylık abonelik - 399,99₺
  };

  // Test ürün ID'leri (Android test için)
  static const Set<String> _testProductIds = {
    'android.test.purchased',
    premiumMonthlyId,
    premiumPlusMonthlyId,
  };

  // Referans fiyatlar (UI'da gösterilecek, gerçek fiyatlar Play Store'dan gelecek)
  static const Map<String, String> referencePrices = {
    premiumMonthlyId: '199,99₺',
    premiumPlusMonthlyId: '399,99₺',
  };

  List<ProductDetails> _products = [];
  List<ProductDetails> get products => _products;

  bool _purchasePending = false;
  bool get purchasePending => _purchasePending;

  StreamSubscription<List<PurchaseDetails>>? _subscription;

  /// IAP servisini başlat
  Future<void> initialize() async {
    _isAvailable = await _iap.isAvailable();
    if (!_isAvailable) {
      debugPrint('In-App Purchase kullanılamıyor');
      return;
    }

    // Satın alma akışını dinle
    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdated,
      onDone: () => _subscription?.cancel(),
      onError: (error) => debugPrint('Satın alma hatası: $error'),
    );

    // Ürünleri yükle
    await loadProducts();
  }

  /// Ürünleri yükle
  Future<void> loadProducts() async {
    if (!_isAvailable) return;

    try {
      final productIds = Platform.isAndroid ? _testProductIds : _productIds;
      final response = await _iap.queryProductDetails(productIds);

      if (response.notFoundIDs.isNotEmpty) {
        debugPrint('Bulunamayan ürünler: ${response.notFoundIDs}');
      }

      if (response.error != null) {
        debugPrint('Ürün sorgulama hatası: ${response.error}');
        return;
      }

      _products = response.productDetails;
      debugPrint('Yüklenen ürünler: ${_products.length}');
    } catch (e) {
      debugPrint('Ürün yükleme hatası: $e');
    }
  }

  /// Satın alma işlemini başlat
  Future<bool> buySubscription(SubscriptionType type) async {
    if (!_isAvailable) {
      debugPrint('IAP servisi kullanılamıyor');
      return false;
    }

    if (_purchasePending) {
      debugPrint('Zaten bir satın alma işlemi devam ediyor');
      return false;
    }

    String productId;
    switch (type) {
      case SubscriptionType.premium:
        productId = premiumMonthlyId;
        break;
      case SubscriptionType.premiumPlus:
        productId = premiumPlusMonthlyId;
        break;
      default:
        debugPrint('Geçersiz abonelik tipi: $type');
        return false;
    }

    // Ürünlerin yüklendiğini kontrol et
    if (_products.isEmpty) {
      debugPrint('Ürünler yüklenmemiş, yükleniyor...');
      await loadProducts();
      if (_products.isEmpty) {
        debugPrint('Ürünler yüklenemedi');
        return false;
      }
    }

    // Ürünü bul
    ProductDetails product;
    try {
      product = _products.firstWhere((p) => p.id == productId);
    } catch (e) {
      debugPrint('Ürün bulunamadı: $productId');
      // Test için ilk ürünü kullan
      if (_products.isNotEmpty) {
        product = _products.first;
        debugPrint('Test ürünü kullanılıyor: ${product.id}');
      } else {
        debugPrint('Ürün bulunamadı ve liste boş');
        return false;
      }
    }

    try {
      _purchasePending = true;

      // Android için özel ayarlar (subscription için)
      if (Platform.isAndroid) {
        final googlePlayPurchaseParam = GooglePlayPurchaseParam(
          productDetails: product,
        );
        // Subscription için buyNonConsumable kullanılır (Google Play Console'da subscription olarak tanımlanmalı)
        await _iap.buyNonConsumable(purchaseParam: googlePlayPurchaseParam);
      } else {
        // iOS için (subscription)
        final storeKitPurchaseParam = AppStorePurchaseParam(
          productDetails: product,
        );
        await _iap.buyNonConsumable(purchaseParam: storeKitPurchaseParam);
      }

      return true;
    } catch (e) {
      debugPrint('Satın alma başlatma hatası: $e');
      _purchasePending = false;
      return false;
    }
  }

  /// Satın alma güncellemelerini işle
  void _onPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) async {
    for (final purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        debugPrint('Satın alma bekleniyor: ${purchaseDetails.productID}');
        continue;
      }

      if (purchaseDetails.status == PurchaseStatus.error) {
        debugPrint('Satın alma hatası: ${purchaseDetails.error}');
        _purchasePending = false;
        await _handlePurchaseError(purchaseDetails);
        continue;
      }

      if (purchaseDetails.status == PurchaseStatus.purchased ||
          purchaseDetails.status == PurchaseStatus.restored) {
        await _handlePurchaseSuccess(purchaseDetails);
      }

      // İşlemi tamamla
      if (purchaseDetails.pendingCompletePurchase) {
        await _iap.completePurchase(purchaseDetails);
      }
    }
  }

  /// Başarılı satın alma callback'i - productId ile çağrılır
  Function(String productId)? onPurchaseSuccess;

  /// Başarılı satın alma işlemini yönet
  Future<void> _handlePurchaseSuccess(PurchaseDetails purchaseDetails) async {
    try {
      debugPrint('Satın alma başarılı: ${purchaseDetails.productID}');

      // Ürün ID'sine göre abonelik tipini kontrol et
      if (purchaseDetails.productID != premiumMonthlyId &&
          purchaseDetails.productID != premiumPlusMonthlyId &&
          purchaseDetails.productID != 'android.test.purchased') {
        debugPrint('Bilinmeyen ürün ID: ${purchaseDetails.productID}');
        _purchasePending = false;
        return;
      }

      // Callback'i çağır (subscription_page'den set edilmiş olacak)
      if (onPurchaseSuccess != null) {
        onPurchaseSuccess!(purchaseDetails.productID);
      }

      _purchasePending = false;
    } catch (e) {
      debugPrint('Satın alma işleme hatası: $e');
      _purchasePending = false;
    }
  }

  /// Satın alma hatasını yönet
  Future<void> _handlePurchaseError(PurchaseDetails purchaseDetails) async {
    debugPrint('Satın alma hatası: ${purchaseDetails.error}');
    _purchasePending = false;
  }

  /// Mevcut satın almaları geri yükle (restore purchases)
  Future<void> restorePurchases() async {
    if (!_isAvailable) return;

    try {
      await _iap.restorePurchases();
    } catch (e) {
      debugPrint('Satın almaları geri yükleme hatası: $e');
    }
  }

  /// Temizlik
  void dispose() {
    _subscription?.cancel();
    _purchaseUpdatedController.close();
  }
}
