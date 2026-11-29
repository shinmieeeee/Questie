import '../../models/group_model.dart';
import '../../services/supabase_service.dart';

class MyGroupsController {
  List<Group> get groups => app.groups;
}