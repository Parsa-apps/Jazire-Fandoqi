import 'dart:async';

import 'package:jazireh_fandoghi/shared/widgets/kid_motion.dart';

/// 🧪 تنظیم سراسری تست‌ها (این فایل را خودِ `flutter test` قبل از هر Suite
/// اجرا می‌کند).
///
/// کیت حرکت `KidMotion` حلقه‌های بی‌پایان (شناور، تنفس، چشمک) دارد؛ اگر در
/// تست‌ها روشن بمانند، `pumpAndSettle` تا ابد منتظر فریم می‌ماند. پس اینجا
/// خاموش می‌شوند: ویجت‌ها همان `child` را بدون انیمیشن می‌سازند و ساختار
/// درخت عوض نمی‌شود. تستِ خودِ کیت این کلید را در `setUp` روشن می‌کند.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  KidMotion.disableAll = true;
  await testMain();
}
