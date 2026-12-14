import { ApiClient } from '../common/ApiClient';
import { AppConfig } from '../common/AppConfig';
import { Normalize } from '../common/Normalize';
import {
  DtApplyDetail,
  DtApplyDetailResp,
  DtApplyItem,
  DtApplyListResp,
  DtApplyPage,
  DtInfoResultItem
} from '../model/ModuleModels';

export class ApplyService {
  static async getList(applyType: string, pageNum: number, pageSize: number): Promise<DtApplyPage> {
    const payload: Record<string, Object> = {
      'action': 'getApplyList',
      'apply_type': applyType,
      'pageSize': pageSize,
      'pageNum': pageNum
    };
    const body: string = await ApiClient.postAction(AppConfig.API_STUDENT_APPLY, payload);
    const resp: DtApplyListResp = JSON.parse(body) as DtApplyListResp;
    return ApplyService.normalizePage(resp.result);
  }

  static async getDetail(applyId: number, applyType: string, batchNo: number): Promise<DtApplyDetail> {
    const payload: Record<string, Object> = {
      'action': 'getApplyDetail',
      'apply_id': applyId,
      'apply_type': applyType,
      'batch_no': batchNo
    };
    const body: string = await ApiClient.postAction(AppConfig.API_STUDENT_APPLY, payload);
    const env: Record<string, Object> = JSON.parse(body) as Record<string, Object>;
    const rawObj: Object | undefined = env['result'] ? env['result'] : env['record'];
    if (rawObj === undefined || rawObj === null) {
      return new DtApplyDetail();
    }
    return ApplyService.normalizeDetail(rawObj as DtApplyDetail);
  }

  private static normalizePage(raw: DtApplyPage): DtApplyPage {
    const page = new DtApplyPage();
    if (!raw) {
      return page;
    }
    const list: DtApplyItem[] = [];
    if (raw.list) {
      for (let i = 0; i < raw.list.length; i++) {
        const r = raw.list[i];
        const item = new DtApplyItem();
        item.id = Normalize.num(r.id);
        item.apply_id = Normalize.num(r.apply_id) > 0 ? Normalize.num(r.apply_id) : Normalize.num(r.id);
        item.title = Normalize.text(r.title);
        item.tea_name = Normalize.text(r.tea_name);
        item.begin_time = Normalize.text(r.begin_time);
        item.end_time = Normalize.text(r.end_time);
        item.apply_time = Normalize.text(r.apply_time);
        item.batch_no = Normalize.num(r.batch_no);
        list.push(item);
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

  private static normalizeDetail(raw: DtApplyDetail): DtApplyDetail {
    const detail = new DtApplyDetail();
    if (!raw) {
      return detail;
    }
    detail.id = Normalize.num(raw.id);
    detail.title = Normalize.text(raw.title);
    detail.tea_name = Normalize.text(raw.tea_name);
    detail.begin_time = Normalize.text(raw.begin_time);
    detail.end_time = Normalize.text(raw.end_time);
    detail.apply_time = Normalize.text(raw.apply_time);
    detail.detail = Normalize.text(raw.detail);
    detail.batch_no = Normalize.num(raw.batch_no);
    detail.judgeend = Normalize.num(raw.judgeend);
    const values: DtInfoResultItem[] = [];
    if (raw.info_result) {
      for (let i = 0; i < raw.info_result.length; i++) {
        const r = raw.info_result[i];
        const item = new DtInfoResultItem();
        item.index = Normalize.num(r.index);
        item.label = Normalize.text(r.label);
        item.configType = Normalize.text(r.configType);
        item.value = Normalize.text(r.value);
        values.push(item);
      }
    }
    detail.info_result = values;
    return detail;
  }
}
