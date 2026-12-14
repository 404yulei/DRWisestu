import { DtAttachment } from './LeaveModels';

export class DtNoticeItem {
  id: number = 0;
  notice_id: number = 0;
  title: string = '';
  notice_priority_name: string = '';
  notice_priority_color: string = '';
  published_date: string = '';
  days: number = 0;
  hours: number = 0;
  mins: number = 0;
  confirm_flag: number = 0;
  confirm_time: string = '';
  is_read: number = 0;
}

export class DtNoticePage {
  list: DtNoticeItem[] = [];
  pageNum: number = 1;
  pageSize: number = 30;
  rowCount: number = 0;
  pageCount: number = 0;
  startIndex: number = 0;
  endIndex: number = 0;
}

export class DtNoticeListResp {
  code: string | number = 0;
  message: string = '';
  result: DtNoticePage = new DtNoticePage();
}

export class DtNoticeDetail {
  id: number = 0;
  title: string = '';
  notice_priority_name: string = '';
  notice_priority_color: string = '';
  dep_name: string = '';
  detail: string = '';
  publish_time: string = '';
  attachment: DtAttachment[] = [];
  confirm_flag: number = 0;
  confirm_time: string = '';
  jude: number = 0;
}

export class DtNoticeDetailResp {
  code: string | number = 0;
  message: string = '';
  record: DtNoticeDetail = new DtNoticeDetail();
}

export class DtApplyItem {
  id: number = 0;
  apply_id: number = 0;
  title: string = '';
  tea_name: string = '';
  begin_time: string = '';
  end_time: string = '';
  apply_time: string = '';
  batch_no: number = 0;
}

export class DtApplyPage {
  list: DtApplyItem[] = [];
  pageNum: number = 1;
  pageSize: number = 30;
  rowCount: number = 0;
  pageCount: number = 0;
  startIndex: number = 0;
  endIndex: number = 0;
}

export class DtApplyListResp {
  code: string | number = 0;
  message: string = '';
  result: DtApplyPage = new DtApplyPage();
}

export class DtInfoResultItem {
  index: number = 0;
  label: string = '';
  configType: string = '';
  value: string = '';
}

export class DtApplyDetail {
  id: number = 0;
  title: string = '';
  tea_name: string = '';
  begin_time: string = '';
  end_time: string = '';
  apply_time: string = '';
  detail: string = '';
  batch_no: number = 0;
  judgeend: number = 0;
  info_result: DtInfoResultItem[] = [];
}

export class DtApplyDetailResp {
  code: string | number = 0;
  message: string = '';
  result: DtApplyDetail = new DtApplyDetail();
}

export class DtApplyNavParam {
  id: number = 0;
  applyType: string = '';
  batchNo: number = 0;
}

export class DtQrCodeResp {
  code: string | number = 0;
  message: string = '';
  qrcode: string = '';
}

export class DtTodoItem {
  id: number = 0;
  menu_id: string = '';
  title: string = '';
  message: string = '';
  days: number = 0;
  hours: number = 0;
  mins: number = 0;
  push_date: string = '';
  link: string = '';
}

export class DtTodoPage {
  list: DtTodoItem[] = [];
  pageNum: number = 1;
  pageSize: number = 30;
  rowCount: number = 0;
  pageCount: number = 0;
  startIndex: number = 0;
  endIndex: number = 0;
}

export class DtTodoListResp {
  code: string | number = 0;
  message: string = '';
  result: DtTodoPage = new DtTodoPage();
}
