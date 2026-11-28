import '../../services/remote/crud.dart';
import '../../api_link.dart';

class HomeRemote {
  final Crud crud;
  HomeRemote(this.crud);
  Future<ApiResult> getDashboard() => crud.getData(ApiLink.home);
}
