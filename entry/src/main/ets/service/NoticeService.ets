import { ApiClient } from '../common/ApiClient';
import { AppConfig } from '../common/AppConfig';
import { Normalize } from '../common/Normalize';
import {
  DtNoticeDetail,
  DtNoticeDetailResp,
  DtNoticeItem,
  DtNoticeListResp,
  DtNoticePage
} from '../model/ModuleModels';
import { DtAttachment } from '../model/LeaveModels';

export class NoticeService {
  static async getList(pageNum: number, pageSize: number): Promise<DtNoticePage> {
    const payload: Record<string, Object> = {
      'action': 'getNotice',
      'pageSize': pageSize,
      'pageNum': pageNum
    };
    const body: string = await ApiClient.postAction(AppConfig.API_STUDENT_NOTICE, payload);
    const resp: DtNoticeListResp = JSON.parse(body) as DtNoticeListResp;
    return NoticeService.normalizePage(resp.result);
  }

  static async getDetail(id: number): Promise<DtNoticeDetail> {
    const payload: Record<string, Object> = {
      'action': 'getNoticeDetail',
      'id': id
    };
    const body: string = await ApiClient.postAction(AppConfig.API_STUDENT_NOTICE, payload);
    const env: Record<string, Object> = JSON.parse(body) as Record<string, Object>;
    const rawObj: Object | undefined = env['record'] ? env['record'] : env['result'];
    if (rawObj === undefined || rawObj === null) {
      return new DtNoticeDetail();
    }
    return NoticeService.normalizeDetail(rawObj as DtNoticeDetail);
  }

  private static normalizePage(raw: DtNoticePage): DtNoticePage {
    const page = new DtNoticePage();
    if (!raw) {
      return page;
    }
    const list: DtNoticeItem[] = [];
    if (raw.list) {
      for (let i = 0; i < raw.list.length; i++) {
        list.push(NoticeService.normalizeItem(raw.list[i]));
      }
    }
    page.list = list;
    page.pageNum = Normalize.num(raw.pageNum);
    page.pageSize = Normalize.num(raw.pageSize) > 0 ? Normalize.num(raw.pageSize) : 30;
    page.rowCount = Normalize.num(raw.rowCount);
    page.pageCount = Normalize.num(raw.pageCount);
    page.startIndex = Normalize.num(raw.startIndex);
    page.endIndex = Normalize.num(raw.endIndex);
    return page;
  }

  private static normalizeItem(r: DtNoticeItem): DtNoticeItem {
    const item = new DtNoticeItem();
    item.id = Normalize.num(r.id);
    item.notice_id = Normalize.num(r.notice_id) > 0 ? Normalize.num(r.notice_id) : Normalize.num(r.id);
    item.title = Normalize.text(r.title);
    item.notice_priority_name = Normalize.text(r.notice_priority_name);
    item.notice_priority_color = Normalize.text(r.notice_priority_color);
    item.published_date = Normalize.text(r.published_date);
    item.days = Normalize.num(r.days);
    item.hours = Normalize.num(r.hours);
    item.mins = Normalize.num(r.mins);
    item.confirm_flag = Normalize.num(r.confirm_flag);
    item.confirm_time = Normalize.text(r.confirm_time);
    item.is_read = Normalize.num(r.is_read);
    return item;
  }

  private static normalizeDetail(raw: DtNoticeDetail): DtNoticeDetail {
    const detail = new DtNoticeDetail();
    if (!raw) {
      return detail;
    }
    detail.id = Normalize.num(raw.id);
    detail.title = Normalize.text(raw.title);
    detail.notice_priority_name = Normalize.text(raw.notice_priority_name);
    detail.notice_priority_color = Normalize.text(raw.notice_priority_color);
    detail.dep_name = Normalize.text(raw.dep_name);
    detail.detail = Normalize.text(raw.detail);
    detail.publish_time = Normalize.text(raw.publish_time);
    detail.confirm_flag = Normalize.num(raw.confirm_flag);
    detail.confirm_time = Normalize.text(raw.confirm_time);
    detail.jude = Normalize.num(raw.jude);
    const attachments: DtAttachment[] = [];
    if (raw.attachment) {
      for (let i = 0; i < raw.attachment.length; i++) {
        const a = raw.attachment[i];
        const item = new DtAttachment();
        item.srcname = Normalize.text(a.srcname);
        item.servername = Normalize.text(a.servername);
        item.link = Normalize.text(a.link);
        attachments.push(item);
      }
    }
    detail.attachment = attachments;
    return detail;
  }
}
