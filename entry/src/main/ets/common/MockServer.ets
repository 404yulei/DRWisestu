import { DateTimeUtil } from './utils/DateTimeUtil';
import {
  DtLoginResp,
  DtMenuColor,
  DtMenuItem,
  DtMenuResp,
  DtServerResp,
  DtUserInfo,
  DtVerifyResp
} from '../model/UserModels';
import {
  DtAttachment,
  DtLeaveDetail,
  DtLeaveInfoResp,
  DtLeaveListResp,
  DtLeavePage,
  DtLeaveRecord,
  DtLeaveTypeOption,
  DtLeaveTypeResp,
  DtLocationAddress,
  DtMultiReviewInfo,
  DtMultiReviewList,
  DtReviewCount,
  DtReviewItem,
  DtTeacherBrief
} from '../model/LeaveModels';

export class MockServer {
  private static createdLeaves: DtLeaveDetail[] = [];
  private static nextId: number = 900001;
  private static readonly SYNTHETIC_TOTAL: number = 65;

  static handle(path: string, action: string, payload: Record<string, Object>): string | null {
    if (path.indexOf('/api/server.api') >= 0 && action === 'queryServer') {
      return MockServer.queryServer();
    }
    if (path.indexOf('/api/user/loginout.api') >= 0) {
      if (action === 'queryVerificationQuestion') {
        return MockServer.queryVerificationQuestion();
      }
      if (action === 'loginStudent' || action === 'loginTeacher' || action === 'loginMaintainer') {
        return MockServer.login(payload);
      }
    }
    if (path.indexOf('/api/user/user.api') >= 0) {
      if (action === 'queryMenus') {
        return MockServer.queryMenus();
      }
      if (action === 'logout') {
        return '{"code":0,"message":"操作成功"}';
      }
    }
    if (path.indexOf('/leave.api') >= 0) {
      if (action === 'getLeaveType') {
        return MockServer.getLeaveType();
      }
      if (action === 'getPassAndLimit') {
        return '{"code":0,"message":"操作成功"}';
      }
      if (action === 'insertLeave') {
        return MockServer.insertLeave(payload);
      }
      if (action === 'getLeaveList') {
        return MockServer.getLeaveList(payload);
      }
      if (action === 'getLeaveInfo') {
        return MockServer.getLeaveInfo(payload);
      }
      if (action === 'getMultiLeaveInfoReview') {
        return MockServer.getMultiLeaveInfoReview();
      }
      if (action === 'deleteLeave') {
        return MockServer.deleteLeave(payload);
      }
    }
    return null;
  }

  private static menuColor(bg: string, bgValue: string): DtMenuColor {
    const color = new DtMenuColor();
    color.background = bg;
    color.text = 'white';
    color.backgroundValue = bgValue;
    return color;
  }

  private static buildMenu(id: string, title: string, icon: string, link: string, bg: string,
    bgValue: string): DtMenuItem {
    const menu = new DtMenuItem();
    menu.id = id;
    menu.title = title;
    menu.icon = icon;
    menu.link = link;
    menu.domain = 'S';
    menu.color = MockServer.menuColor(bg, bgValue);
    menu.view_permit = true;
    menu.edit_permit = true;
    return menu;
  }

  private static menus(): DtMenuItem[] {
    const list: DtMenuItem[] = [];
    list.push(MockServer.buildMenu('leave', '请假', 'calendar', '/student/leave/index', 'green', 'A5D6A7'));
    list.push(MockServer.buildMenu('notice', '通知', 'bullhorn', '/student/notice/index', 'blue', '90CAF9'));
    list.push(MockServer.buildMenu('signin', '签到', 'checkmark', '/student/signin/index', 'orange', 'FFCC80'));
    list.push(MockServer.buildMenu('apply', '申请', 'form', '/student/apply/index', 'purple', 'CE93D8'));
    list.push(MockServer.buildMenu('process', '流程', 'sitemap', '/student/process/index', 'teal', '80CBC4'));
    list.push(MockServer.buildMenu('repair', '报修', 'wrench', '/student/repair/index', 'indigo', '9FA8DA'));
    list.push(MockServer.buildMenu('sanitation', '查寝', 'home', '/student/sanitation/index', 'cyan', '80DEEA'));
    list.push(MockServer.buildMenu('news', '新闻', 'newspaper', '/student/news/index', 'red', 'EF9A9A'));
    return list;
  }

  private static queryServer(): string {
    const resp = new DtServerResp();
    resp.code = 0;
    resp.id = '10001';
    resp.name = '测试大学';
    resp.server = 'https://mock.neumooc.com';
    resp.captcha = true;
    return JSON.stringify(resp);
  }

  private static queryVerificationQuestion(): string {
    const resp = new DtVerifyResp();
    resp.code = 0;
    resp.verification_id = 'mock-vid-' + Date.now().toString();
    resp.verification_image = '';
    return JSON.stringify(resp);
  }

  private static login(payload: Record<string, Object>): string {
    const resp = new DtLoginResp();
    resp.code = 0;
    resp.message = '操作成功';
    const user = new DtUserInfo();
    const loginName: string = String(payload['login_name'] ?? '');
    user.login_name = loginName.length > 0 ? loginName : '20210001';
    user.name = '张三';
    user.role_type = 'S';
    user.role_id = '1';
    user.dep_no = '01';
    resp.user = user;
    resp.menus = MockServer.menus();
    resp.counsellorLabel = '辅导员';
    resp.captcha = true;
    resp.compelMob = 0;
    return JSON.stringify(resp);
  }

  private static queryMenus(): string {
    const resp = new DtMenuResp();
    resp.code = 0;
    resp.menus = MockServer.menus();
    return JSON.stringify(resp);
  }

  private static getLeaveType(): string {
    const resp = new DtLeaveTypeResp();
    resp.code = 0;
    const list: DtLeaveTypeOption[] = [];
    const a = new DtLeaveTypeOption();
    a.label = '病假';
    a.value = '1';
    const b = new DtLeaveTypeOption();
    b.label = '事假';
    b.value = '2';
    const c = new DtLeaveTypeOption();
    c.label = '其他';
    c.value = '3';
    list.push(a);
    list.push(b);
    list.push(c);
    resp.list = list;
    return JSON.stringify(resp);
  }

  private static typeNameById(id: string): string {
    if (id === '1') {
      return '病假';
    }
    if (id === '2') {
      return '事假';
    }
    return '其他';
  }

  private static buildRecordFromDetail(detail: DtLeaveDetail): DtLeaveRecord {
    const record = new DtLeaveRecord();
    record.id = detail.id;
    record.leave_type_name = detail.leave_type_name;
    record.short_time = detail.short_time;
    record.time_info = detail.time_info;
    record.leave_time = detail.short_time + '(' + detail.time_info + ')';
    record.walk_out = detail.walk_out === '是' ? 1 : 0;
    record.city_out = detail.city_out;
    record.province_out = detail.province_out;
    record.review_name = detail.review_name;
    record.need_report = detail.need_report;
    record.report_status_name = detail.report_status_name;
    return record;
  }

  private static syntheticRecord(index: number): DtLeaveRecord {
    const record = new DtLeaveRecord();
    record.id = 1000 + index;
    const typeNames: string[] = ['病假', '事假', '其他'];
    record.leave_type_name = typeNames[index % 3];
    const day: string = index % 28 + 1 < 10 ? '0' + (index % 28 + 1).toString() : (index % 28 + 1).toString();
    record.short_time = '2024-05-' + day + ' 08:00 ~ 2024-05-' + day + ' 18:00';
    record.time_info = (index % 3 + 1).toString() + '天';
    record.leave_time = record.short_time + '(' + record.time_info + ')';
    record.walk_out = index % 2;
    record.city_out = index % 4 === 0 ? 1 : 0;
    record.province_out = index % 6 === 0 ? 1 : 0;
    if (index % 3 === 0) {
      record.review_name = '审批中';
    } else if (index % 3 === 1) {
      record.review_name = '审批通过';
    } else {
      record.review_name = '驳回';
    }
    if (record.review_name === '审批通过' && index % 2 === 0) {
      record.need_report = 1;
      record.report_status_name = '已销假';
    } else {
      record.need_report = 0;
      record.report_status_name = '';
    }
    return record;
  }

  private static getLeaveList(payload: Record<string, Object>): string {
    const pageNum: number = payload['pageNum'] === undefined ? 1 : Number(payload['pageNum']);
    const pageSize: number = payload['pageSize'] === undefined ? 30 : Number(payload['pageSize']);
    const all: DtLeaveRecord[] = [];
    for (let i = 0; i < MockServer.createdLeaves.length; i++) {
      all.push(MockServer.buildRecordFromDetail(MockServer.createdLeaves[i]));
    }
    for (let i = 0; i < MockServer.SYNTHETIC_TOTAL; i++) {
      all.push(MockServer.syntheticRecord(i));
    }
    const total: number = all.length;
    const pageCount: number = Math.ceil(total / pageSize);
    const start: number = (pageNum - 1) * pageSize;
    const pageList: DtLeaveRecord[] = [];
    if (start < total) {
      const end: number = Math.min(start + pageSize, total);
      for (let i = start; i < end; i++) {
        pageList.push(all[i]);
      }
    }
    const page = new DtLeavePage();
    page.list = pageList;
    page.pageNum = pageNum;
    page.pageSize = pageSize;
    page.rowCount = total;
    page.pageCount = pageCount;
    page.startIndex = start + 1;
    page.endIndex = Math.min(start + pageSize, total);
    const resp = new DtLeaveListResp();
    resp.code = 0;
    resp.list = page;
    return JSON.stringify(resp);
  }

  private static syntheticDetail(id: number): DtLeaveDetail {
    const index: number = id - 1000;
    const record: DtLeaveRecord = MockServer.syntheticRecord(index);
    const detail = new DtLeaveDetail();
    detail.id = record.id;
    detail.leave_type_name = record.leave_type_name;
    detail.short_time = record.short_time;
    detail.time_info = record.time_info;
    detail.leave_time = record.leave_time;
    detail.review_name = record.review_name;
    detail.walk_out = record.walk_out === 1 ? '是' : '否';
    detail.city_out = record.city_out;
    detail.province_out = record.province_out;
    detail.reason = '身体不适，需要回家休养治疗，特此请假。';
    detail.create_time = '2024-05-01 09:12';
    detail.name = '张三';
    detail.need_report = record.need_report;
    detail.report_status_name = record.report_status_name;
    detail.report_time = record.need_report === 1 ? '2024-05-03 19:20' : '';
    detail.begin_time = '2024-05-01 08:00';
    detail.end_time = '2024-05-03 18:00';
    detail.leave_multi_id = null;
    const addr = new DtLocationAddress();
    addr.address = '辽宁省大连市甘井子区软件园路8号';
    detail.location = addr;
    detail.attachment = [];
    detail.report_attachment = [];
    if (record.review_name === '审批中') {
      detail.review_status = 'W';
      detail.color = 'blue';
    } else if (record.review_name === '审批通过') {
      detail.review_status = 'A';
      detail.color = 'green';
    } else {
      detail.review_status = 'R';
      detail.color = 'red';
    }
    return detail;
  }

  private static getLeaveInfo(payload: Record<string, Object>): string {
    const leaveId: number = payload['leave_id'] === undefined ? 0 : Number(payload['leave_id']);
    let detail: DtLeaveDetail | null = null;
    for (let i = 0; i < MockServer.createdLeaves.length; i++) {
      if (MockServer.createdLeaves[i].id === leaveId) {
        detail = MockServer.createdLeaves[i];
        break;
      }
    }
    if (detail === null) {
      detail = MockServer.syntheticDetail(leaveId);
    }
    const resp = new DtLeaveInfoResp();
    resp.code = 0;
    resp.list = detail;
    const count = new DtReviewCount();
    const reviewList: DtReviewItem[] = [];
    const nextTeacher: DtTeacherBrief[] = [];
    if (detail.review_status === 'W') {
      count.count = 0;
      const t1 = new DtTeacherBrief();
      t1.teacher_no = 'T001';
      t1.name = '李老师';
      const t2 = new DtTeacherBrief();
      t2.teacher_no = 'T002';
      t2.name = '王老师';
      nextTeacher.push(t1);
      nextTeacher.push(t2);
    } else if (detail.review_status === 'A') {
      count.count = 1;
      const item = new DtReviewItem();
      item.id = 1;
      item.teacher_no = 'T001';
      item.teacher_name = '李老师';
      item.review_time = '2024-05-01 10:30';
      item.review_status = 'A';
      item.review_status_name = '审批通过';
      item.opinion = '同意';
      reviewList.push(item);
    } else {
      count.count = 1;
      const item = new DtReviewItem();
      item.id = 1;
      item.teacher_no = 'T001';
      item.teacher_name = '李老师';
      item.review_time = '2024-05-01 10:30';
      item.review_status = 'R';
      item.review_status_name = '驳回';
      item.opinion = '请假理由不充分，请补充材料';
      reviewList.push(item);
    }
    resp.review_num = count;
    resp.review_list = reviewList;
    resp.nextTeacher = nextTeacher;
    return JSON.stringify(resp);
  }

  private static getMultiLeaveInfoReview(): string {
    const resp = new DtMultiReviewList();
    resp.code = 0;
    resp.review_list = [];
    const info = new DtMultiReviewInfo();
    info.teacher_name = '';
    info.teacher_no = '';
    info.create_time_short = '';
    resp.list = info;
    return JSON.stringify(resp);
  }

  private static parseAttachmentList(raw: string): DtAttachment[] {
    const result: DtAttachment[] = [];
    if (raw.length === 0) {
      return result;
    }
    try {
      const parsed: DtAttachment[] = JSON.parse(raw) as DtAttachment[];
      for (let i = 0; i < parsed.length; i++) {
        result.push(parsed[i]);
      }
    } catch (err) {
      return result;
    }
    return result;
  }

  private static insertLeave(payload: Record<string, Object>): string {
    const detail = new DtLeaveDetail();
    detail.id = MockServer.nextId;
    MockServer.nextId = MockServer.nextId + 1;
    const typeId: string = String(payload['leave_type_id'] ?? '1');
    detail.leave_type_name = MockServer.typeNameById(typeId);
    detail.begin_time = String(payload['begin_time'] ?? '');
    detail.end_time = String(payload['end_time'] ?? '');
    detail.short_time = detail.begin_time + ' ~ ' + detail.end_time;
    detail.time_info = '1天';
    detail.leave_time = detail.short_time + '(' + detail.time_info + ')';
    detail.review_name = '审批中';
    detail.review_status = 'W';
    detail.color = 'blue';
    const walkOut: number = payload['walk_out'] === undefined ? 0 : Number(payload['walk_out']);
    detail.walk_out = walkOut === 1 ? '是' : '否';
    detail.city_out = Number(String(payload['city_out'] ?? '0'));
    detail.province_out = Number(String(payload['province_out'] ?? '0'));
    detail.reason = String(payload['reason'] ?? '');
    detail.create_time = DateTimeUtil.nowDateHourMinute();
    detail.name = String(payload['student_name'] ?? '张三');
    detail.need_report = 0;
    detail.report_status_name = '';
    detail.report_time = '';
    detail.leave_multi_id = null;
    detail.attachment = MockServer.parseAttachmentList(String(payload['attachment'] ?? ''));
    const locationRaw: string = String(payload['location'] ?? '');
    if (locationRaw.length > 0) {
      const addr = new DtLocationAddress();
      addr.address = '当前位置';
      detail.location = addr;
    } else {
      detail.location = null;
    }
    detail.report_attachment = [];
    MockServer.createdLeaves.unshift(detail);
    return '{"code":0,"message":"操作成功"}';
  }

  private static deleteLeave(payload: Record<string, Object>): string {
    const leaveId: number = payload['leave_id'] === undefined ? 0 : Number(payload['leave_id']);
    const remain: DtLeaveDetail[] = [];
    for (let i = 0; i < MockServer.createdLeaves.length; i++) {
      if (MockServer.createdLeaves[i].id !== leaveId) {
        remain.push(MockServer.createdLeaves[i]);
      }
    }
    MockServer.createdLeaves = remain;
    return '{"code":0,"message":"操作成功"}';
  }

  static uploadMock(): string {
    const attachment = new DtAttachment();
    attachment.srcname = 'mock_' + Date.now().toString() + '.jpg';
    attachment.servername = attachment.srcname;
    attachment.link = '/upload/mock/' + attachment.srcname;
    return JSON.stringify(attachment);
  }
}
