import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/maintenance/domain/entities/template_pack.dart';

abstract interface class TemplatePackRepository {
  Future<Result<List<TemplatePack>>> loadPacks();
}
