import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'tangem_service.dart';

final tangemServiceProvider = Provider<TangemService>((ref) {
  return TangemService();
});
