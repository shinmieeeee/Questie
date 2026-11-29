import '../../models/subject_model.dart';
import '../../services/supabase_service.dart';

class SubjectsController {
  List<Subject> get subjects => app.subjects;
}