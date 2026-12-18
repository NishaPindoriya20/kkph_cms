import 'package:complain_management/constants/constant.dart';

const _api = '$databaseUrl/api/v1/complaint';

///login
const String loginUrl = '$_api/auth/login';

///logout
const String logoutUrl = '$_api/auth/logout';

///get_languages_list
const String languageListUrl = '$_api/get_languages_list';

///get_language_version
const String getLanguageVersionUrl = '$_api/get_language_version';

///get_profile
const String getProfileUrl = '$_api/auth/profile';

///update_profile
const String updateProfileUrl = '$_api/auth/update-profile';

///update_password
const String updatePasswordUrl = '$_api/auth/update-password';

///complaints
const String complaintsUrl = '$_api/complaints';

///update (To perform action like start, hold, complete)
const String updateComplaintUrl = '$_api/complaints/update';

///analytics
const String analyticsUrl = '$_api/analytics';

///public-config
const String publicConfigUrl = '$_api/settings/public-config';

///wards
const String wardsUrl = '$_api/wards';

/// forget password
const String sendResetPasswordLinkUrl = '$_api/auth/forgot-password';

///create department complaint
const String createDepartmentComplaintUrl = '$databaseUrl/api/v1/department-complaints';

/// get department complaints
const String getDepartmentComplaintsUrl = '$databaseUrl/api/v1/department-complaints';

///get department
const String getDepartmentUrl = '$_api/departments';

///department-complaints/close
const String closeDepartmentComplaintsUrl = '$databaseUrl/api/v1/department-complaints/close';

///department-complaints/reopen
const String reopenDepartmentComplaintsUrl = '$databaseUrl/api/v1/department-complaints/reopen';

///send-messages
const String sendMessagesUrl = '$databaseUrl/api/v1/department-complaints/send-messages';


///messages
const String getMessagesUrl = '$databaseUrl/api/v1/department-complaints/messages';
