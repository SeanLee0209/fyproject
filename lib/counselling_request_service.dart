
class CounsellingRequestService {
  static final CounsellingRequestService _instance =
      CounsellingRequestService._internal();

  factory CounsellingRequestService() => _instance;
  CounsellingRequestService._internal();

  final List<Map<String, dynamic>> _requests = [];

  List<Map<String, dynamic>> get requests => _requests;

  void addRequest(String username, String issue) {
    _requests.add({
      "username": username,
      "issue": issue,
      "status": "Pending",
    });
  }
}
