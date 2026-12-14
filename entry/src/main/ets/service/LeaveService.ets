import { ApiClient } from '../common/ApiClient';
import { AppConfig } from '../common/AppConfig';
import { ApiBusinessError } from '../model/ApiResponse';
import {
  DtAttachment,
  DtInsertLeaveReq,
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

export class LeaveService {
  static async getLeaveTypes(editPermitValue: boolean): Promise<DtLeaveTypeOption[]> {
    const attempts: Object[] = [];
    attempts.push(editPermitValue);
    attempts.push(!editPermitValue);
    attempts.push(editPermitValue ? 'true' : 'false');
    attempts.push(editPermitValue ? 1 : 0);
    for (let i = 0; i < attempts.length; i++) {
      const result = await LeaveService.tryGetLeaveTypes(attempts[i]);
      if (result !== null) {
        return result;
      }
    }
    return [];
  }

  private static async tryGetLeaveTypes(permitValue: Object): Promise<DtLeaveTypeOption[] | null> {
    try {
      const payload: Record<string, Object> = {
        'action': 'getLeaveType',
        'edit_permit': permitValue
      };
      const body: string = await ApiClient.postAction(AppConfig.API_STUDENT_LEAVE, payload);
      const resp: DtLeaveTypeResp = JSON.parse(body) as DtLeaveTypeResp;
      return resp.list === undefined || resp.list === null ? [] : resp.list;
    } catch (err) {
      if (err instanceof ApiBusinessError && (err.code === '501' || err.code === '2001')) {
        return null;
      }
      if (err instanceof Error) {
        throw err;
      }
      throw new ApiBusinessError('-1', '请假类型加载失败');
    }
  }

  static async getPassAndLimit(leaveTypeId: string, beginTime: string, endTime: string): Promise<void> {
    const payload: Record<string, Object> = {
      'action': 'getPassAndLimit',
      'leave_type_id': leaveTypeId,
      'begin_time': beginTime,
      'end_time': endTime
    };
    await ApiClient.postAction(AppConfig.API_STUDENT_LEAVE, payload);
  }

  static async insertLeave(req: DtInsertLeaveReq): Promise<void> {
    const payload: Record<string, Object> = {
      'action': 'insertLeave',
      'student_no': req.student_no,
      'student_name': req.student_name,
      'leave_type_id': req.leave_type_id,
      'begin_time': req.begin_time,
      'end_time': req.end_time,
      'walk_out': req.walk_out,
      'city_out': req.city_out,
      'province_out': req.province_out,
      'reason': req.reason,
      'contact': req.contact,
      'attachment': req.attachment,
      'location': req.location
    };
    await ApiClient.postAction(AppConfig.API_STUDENT_LEAVE, payload);
  }

  static async getLeaveList(loginName: string, pageNum: number, pageSize: number): Promise<DtLeavePage> {
    const payload: Record<string, Object> = {
      'action': 'getLeaveList',
      'login_name': loginName,
      'pageSize': pageSize,
      'pageNum': pageNum
    };
    const body: string = await ApiClient.postAction(AppConfig.API_STUDENT_LEAVE, payload);
    const resp: DtLeaveListResp = JSON.parse(body) as DtLeaveListResp;
    return LeaveService.normalizePage(resp.list);
  }

  static async getLeaveInfo(loginName: string, leaveId: number): Promise<DtLeaveInfoResp> {
    const payload: Record<string, Object> = {
      'action': 'getLeaveInfo',
      'login_name': loginName,
      'leave_id': leaveId
    };
    const body: string = await ApiClient.postAction(AppConfig.API_STUDENT_LEAVE, payload);
    const resp: DtLeaveInfoResp = JSON.parse(body) as DtLeaveInfoResp;
    return LeaveService.normalizeInfo(resp);
  }

  static async getMultiLeaveInfoReview(id: number): Promise<DtMultiReviewList> {
    const payload: Record<string, Object> = {
      'action': 'getMultiLeaveInfoReview',
      'id': id
    };
    const body: string = await ApiClient.postAction(AppConfig.API_STUDENT_LEAVE, payload);
    const resp: DtMultiReviewList = JSON.parse(body) as DtMultiReviewList;
    return LeaveService.normalizeMulti(resp);
  }

  static async deleteLeave(leaveId: number): Promise<void> {
    const payload: Record<string, Object> = {
      'action': 'deleteLeave',
      'leave_id': leaveId
    };
    await ApiClient.postAction(AppConfig.API_STUDENT_LEAVE, payload);
  }

  static async getEncryptionQrCode(leaveId: number): Promise<string> {
    const payload: Record<string, Object> = {
      'action': 'getEncryptionQrCode',
      'leave_id': leaveId
    };
    const body: string = await ApiClient.postAction(AppConfig.API_STUDENT_LEAVE, payload);
    const env: Record<string, Object> = JSON.parse(body) as Record<string, Object>;
    const qr: Object | undefined = env['qrcode'];
    if (qr === undefined || qr === null) {
      return '';
    }
    return String(qr);
  }

  private static text(v: string): string {
    return v ? v : '';
  }

  private static num(v: number): number {
    return v ? v : 0;
  }

  private static normalizeAttachment(a: DtAttachment): DtAttachment {
    const r = new DtAttachment();
    r.srcname = LeaveService.text(a.srcname);
    r.servername = LeaveService.text(a.servername);
    r.link = LeaveService.text(a.link);
    r.localUri = LeaveService.text(a.localUri);
    return r;
  }

  private static normalizeAttachments(list: DtAttachment[]): DtAttachment[] {
    const out: DtAttachment[] = [];
    if (!list) {
      return out;
    }
    for (let i = 0; i < list.length; i++) {
      out.push(LeaveService.normalizeAttachment(list[i]));
    }
    return out;
  }

  private static normalizeRecord(r: DtLeaveRecord): DtLeaveRecord {
    const rec = new DtLeaveRecord();
    rec.id = LeaveService.num(r.id);
    rec.leave_type_name = LeaveService.text(r.leave_type_name);
    rec.short_time = LeaveService.text(r.short_time);
    rec.time_info = LeaveService.text(r.time_info);
    rec.leave_time = LeaveService.text(r.leave_time);
    rec.walk_out = LeaveService.num(r.walk_out);
    rec.city_out = LeaveService.num(r.city_out);
    rec.province_out = LeaveService.num(r.province_out);
    rec.review_name = LeaveService.text(r.review_name);
    rec.need_report = LeaveService.num(r.need_report);
    rec.report_status_name = LeaveService.text(r.report_status_name);
    return rec;
  }

  private static normalizeReview(r: DtReviewItem): DtReviewItem {
    const item = new DtReviewItem();
    item.id = LeaveService.num(r.id);
    item.teacher_no = LeaveService.text(r.teacher_no);
    item.teacher_name = LeaveService.text(r.teacher_name);
    item.review_time = LeaveService.text(r.review_time);
    item.review_status = LeaveService.text(r.review_status);
    item.review_status_name = LeaveService.text(r.review_status_name);
    const opinion: string = LeaveService.text(r.opinion === null ? '' : r.opinion);
    item.opinion = opinion.length > 0 ? opinion : null;
    return item;
  }

  private static normalizeTeacher(t: DtTeacherBrief): DtTeacherBrief {
    const r = new DtTeacherBrief();
    r.teacher_no = LeaveService.text(t.teacher_no);
    r.name = LeaveService.text(t.name);
    return r;
  }

  private static normalizePage(raw: DtLeavePage): DtLeavePage {
    const page = new DtLeavePage();
    if (!raw) {
      return page;
    }
    const list: DtLeaveRecord[] = [];
    if (raw.list) {
      for (let i = 0; i < raw.list.length; i++) {
        list.push(LeaveService.normalizeRecord(raw.list[i]));
      }
    }
    page.list = list;
    page.pageNum = LeaveService.num(raw.pageNum);
    page.pageSize = LeaveService.num(raw.pageSize) > 0 ? LeaveService.num(raw.pageSize) : 30;
    page.rowCount = LeaveService.num(raw.rowCount);
    page.pageCount = LeaveService.num(raw.pageCount);
    page.startIndex = LeaveService.num(raw.startIndex);
    page.endIndex = LeaveService.num(raw.endIndex);
    return page;
  }

  private static normalizeDetail(d: DtLeaveDetail): DtLeaveDetail {
    const r = new DtLeaveDetail();
    if (!d) {
      return r;
    }
    r.id = LeaveService.num(d.id);
    r.leave_type_name = LeaveService.text(d.leave_type_name);
    const shortTime: string = LeaveService.text(d.short_time);
    const timeInfo: string = LeaveService.text(d.time_info);
    r.short_time = shortTime;
    r.time_info = timeInfo;
    let leaveTime: string = LeaveService.text(d.leave_time);
    if (leaveTime.length === 0 && shortTime.length > 0) {
      leaveTime = shortTime + '(' + timeInfo + ')';
    }
    r.leave_time = leaveTime;
    r.review_name = LeaveService.text(d.review_name);
    r.review_status = LeaveService.text(d.review_status);
    const walkOut: string = LeaveService.text(d.walk_out);
    if (walkOut === '1') {
      r.walk_out = '是';
    } else if (walkOut === '0') {
      r.walk_out = '否';
    } else {
      r.walk_out = walkOut;
    }
    r.city_out = LeaveService.num(d.city_out);
    r.province_out = LeaveService.num(d.province_out);
    r.reason = LeaveService.text(d.reason);
    r.create_time = LeaveService.text(d.create_time);
    r.need_report = LeaveService.num(d.need_report);
    r.report_time = LeaveService.text(d.report_time);
    r.report_status_name = LeaveService.text(d.report_status_name);
    r.name = LeaveService.text(d.name);
    r.color = LeaveService.text(d.color);
    r.begin_time = LeaveService.text(d.begin_time);
    r.end_time = LeaveService.text(d.end_time);
    r.leave_multi_id = d.leave_multi_id ? Number(d.leave_multi_id) : null;
    if (d.location) {
      const loc = new DtLocationAddress();
      loc.address = LeaveService.text(d.location.address);
      r.location = loc;
    } else {
      r.location = null;
    }
    r.attachment = LeaveService.normalizeAttachments(d.attachment);
    r.report_attachment = LeaveService.normalizeAttachments(d.report_attachment);
    return r;
  }

  private static normalizeInfo(resp: DtLeaveInfoResp): DtLeaveInfoResp {
    const out = new DtLeaveInfoResp();
    if (!resp) {
      return out;
    }
    out.code = resp.code;
    out.message = resp.message;
    out.list = LeaveService.normalizeDetail(resp.list);
    const count = new DtReviewCount();
    count.count = resp.review_num ? LeaveService.num(resp.review_num.count) : 0;
    out.review_num = count;
    const reviews: DtReviewItem[] = [];
    if (resp.review_list) {
      for (let i = 0; i < resp.review_list.length; i++) {
        reviews.push(LeaveService.normalizeReview(resp.review_list[i]));
      }
    }
    out.review_list = reviews;
    const teachers: DtTeacherBrief[] = [];
    if (resp.nextTeacher) {
      for (let i = 0; i < resp.nextTeacher.length; i++) {
        teachers.push(LeaveService.normalizeTeacher(resp.nextTeacher[i]));
      }
    }
    out.nextTeacher = teachers;
    return out;
  }

  private static normalizeMulti(resp: DtMultiReviewList): DtMultiReviewList {
    const out = new DtMultiReviewList();
    if (!resp) {
      return out;
    }
    out.code = resp.code;
    out.message = resp.message;
    const reviews: DtReviewItem[] = [];
    if (resp.review_list) {
      for (let i = 0; i < resp.review_list.length; i++) {
        reviews.push(LeaveService.normalizeReview(resp.review_list[i]));
      }
    }
    out.review_list = reviews;
    const info = new DtMultiReviewInfo();
    if (resp.list) {
      info.teacher_name = LeaveService.text(resp.list.teacher_name);
      info.teacher_no = LeaveService.text(resp.list.teacher_no);
      info.create_time_short = LeaveService.text(resp.list.create_time_short);
    }
    out.list = info;
    return out;
  }
}
