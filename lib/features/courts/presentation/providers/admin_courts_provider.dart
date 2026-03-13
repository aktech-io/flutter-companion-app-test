import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/admin_courts_service.dart';

final adminCourtsServiceProvider =
    Provider((ref) => AdminCourtsService());
