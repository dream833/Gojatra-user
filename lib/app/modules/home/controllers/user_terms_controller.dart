import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../data/functions/app_config.dart';

class UserTermsController extends GetxController {
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  final terms = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchTerms();
  }

  Future<void> fetchTerms() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final uri = Uri.parse('$BASE_URL$USER_TERMS_URL?audience=user');
      final res = await http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 12));
      if (res.body.trimLeft().startsWith('{')) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic> && decoded['success'] == true) {
          final raw = decoded['data'];
          if (raw is List) {
            terms.assignAll(
              raw
                  .whereType<Map>()
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList(),
            );
            isLoading.value = false;
            return;
          }
        }
        errorMessage.value =
            (decoded['message'] ?? 'Unable to load terms.').toString();
      } else {
        errorMessage.value = 'Invalid server response.';
      }
    } catch (_) {
      errorMessage.value = 'Could not load terms. Check your connection.';
    }
    isLoading.value = false;
  }
}
