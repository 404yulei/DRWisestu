export class AppConfig {
  static readonly PORTAL_URL: string = 'https://wisestu.neumooc.com/portal';
  static readonly APP_VERSION: string = '2.0.1';
  static readonly APP_TITLE: string = 'DR智慧学工';
  static readonly MOCK_ENABLED: boolean = false;
  static readonly FILE_UPLOADER: string = '/api/file_uploader.jsp';
  static readonly PICTURE_EXTS: string[] = ['jpg', 'jpeg', 'png'];
  static readonly MAX_PICTURE_COUNT: number = 4;
  static readonly MAX_PICTURE_SIZE: number = 5242880;
  static readonly BAIDU_AK: string = '';

  static readonly API_SERVER: string = '/api/server.api';
  static readonly API_LOGINOUT: string = '/api/user/loginout.api';
  static readonly API_USER: string = '/api/user/user.api';
  static readonly API_STUDENT_LEAVE: string = '/api/student/leave/leave.api';
  static readonly API_STUDENT_NOTICE: string = '/api/student/notice/notice.api';
  static readonly API_STUDENT_APPLY: string = '/api/student/apply/apply.api';
  static readonly API_STUDENT_HOME: string = '/api/student/home/home.api';
  static readonly API_PUSH: string = '/api/push/push.api';
  static readonly API_STU_INFO: string = '/api/student/basic/stuInfo.api';

  // 真实环境只读联调保护：开启后仅允许查询类 action，写操作一律拦截，避免写入真实数据。
  static readonly READ_ONLY: boolean = false;
  private static readonly READ_ONLY_ACTIONS: string[] = [
    'queryServer',
    'queryVerificationQuestion',
    'loginStudent',
    'loginTeacher',
    'loginMaintainer',
    'reconnect',
    'queryMenus',
    'getLeaveType',
    'getPassAndLimit',
    'getLeaveList',
    'getLeaveInfo',
    'getMultiLeaveInfoReview',
    'getEncryptionQrCode',
    'getNotice',
    'getNoticeDetail',
    'getStuManageIsExist',
    'queryListStu',
    'queryFeedbackListStu',
    'getApplyList',
    'getHisApplyList',
    'getApplyDetail',
    'getCount',
    'getHomeList',
    'queryMyStuInfo',
    'queryMyTeaInfo',
    'queryUserQrCode',
    'queryResultOfFunction',
    'queryDefaultStatPeriod',
    'queryBadgeCount',
    'queryPrivacyPolicy',
    'queryTermsOfUse',
    'queryVersion'
  ];

  static isReadOnlyAction(action: string): boolean {
    return AppConfig.READ_ONLY_ACTIONS.indexOf(action) >= 0;
  }

  /** 真实联网模式下，非白名单 action 视为写操作并拦截 */
  static isWriteBlocked(action: string): boolean {
    if (AppConfig.MOCK_ENABLED || !AppConfig.READ_ONLY) {
      return false;
    }
    return !AppConfig.isReadOnlyAction(action);
  }
}

export class QuasarColors {
  static map(name: string): string {
    if (name === 'green') {
      return '#4CAF50';
    }
    if (name === 'red') {
      return '#F44336';
    }
    if (name === 'orange') {
      return '#FF9800';
    }
    if (name === 'teal') {
      return '#009688';
    }
    if (name === 'blue') {
      return '#2196F3';
    }
    if (name === 'purple') {
      return '#9C27B0';
    }
    if (name === 'light-green') {
      return '#8BC34A';
    }
    if (name === 'cyan') {
      return '#00BCD4';
    }
    if (name === 'indigo') {
      return '#3F51B5';
    }
    if (name === 'brown') {
      return '#795548';
    }
    if (name === 'grey') {
      return '#9E9E9E';
    }
    return '#1976D2';
  }
}
