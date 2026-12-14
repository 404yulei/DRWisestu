export class DtAttachment {
  srcname: string = '';
  servername: string = '';
  link: string = '';
  localUri: string = '';
}

export class DtAttachmentPayload {
  srcname: string = '';
  servername: string = '';
  link: string = '';
}

export class DtLocationPoint {
  lng: number = 0;
  lat: number = 0;
}

export class DtAddressComponents {
  province: string = '';
  city: string = '';
  district: string = '';
  street: string = '';
}

export class DtLocationInfo {
  point: DtLocationPoint = new DtLocationPoint();
  address: string = '';
  addressComponents: DtAddressComponents = new DtAddressComponents();

  toJsonString(): string {
    const payload = new DtLocationPayload();
    payload.point = this.point;
    payload.address = this.address;
    payload.addressComponents = this.addressComponents;
    return JSON.stringify(payload);
  }
}

export class DtLocationPayload {
  point: DtLocationPoint = new DtLocationPoint();
  address: string = '';
  addressComponents: DtAddressComponents = new DtAddressComponents();
}

export class DtLeaveTypeOption {
  label: string = '';
  value: string = '';
}

export class DtLeaveTypeResp {
  code: string | number = 0;
  message: string = '';
  list: DtLeaveTypeOption[] = [];
}

export class DtLeaveRecord {
  id: number = 0;
  leave_type_name: string = '';
  short_time: string = '';
  time_info: string = '';
  leave_time: string = '';
  walk_out: number = 0;
  city_out: number = 0;
  province_out: number = 0;
  review_name: string = '';
  need_report: number = 0;
  report_status_name: string = '';
}

export class DtLeavePage {
  list: DtLeaveRecord[] = [];
  pageNum: number = 0;
  pageSize: number = 30;
  rowCount: number = 0;
  pageCount: number = 0;
  startIndex: number = 0;
  endIndex: number = 0;
}

export class DtLeaveListResp {
  code: string | number = 0;
  message: string = '';
  list: DtLeavePage = new DtLeavePage();
}

export class DtReviewItem {
  id: number = 0;
  teacher_no: string = '';
  teacher_name: string = '';
  review_time: string = '';
  review_status: string = '';
  review_status_name: string = '';
  opinion: string | null = null;
}

export class DtTeacherBrief {
  teacher_no: string = '';
  name: string = '';
}

export class DtReviewCount {
  count: number = 0;
}

export class DtLocationAddress {
  address: string = '';
}

export class DtLeaveDetail {
  id: number = 0;
  leave_type_name: string = '';
  short_time: string = '';
  time_info: string = '';
  leave_time: string = '';
  review_name: string = '';
  review_status: string = '';
  walk_out: string = '';
  city_out: number = 0;
  province_out: number = 0;
  reason: string = '';
  create_time: string = '';
  location: DtLocationAddress | null = null;
  attachment: DtAttachment[] = [];
  need_report: number = 0;
  report_time: string = '';
  report_status_name: string = '';
  report_attachment: DtAttachment[] = [];
  leave_multi_id: number | null = null;
  name: string = '';
  color: string = '';
  begin_time: string = '';
  end_time: string = '';
}

export class DtLeaveInfoResp {
  code: string | number = 0;
  message: string = '';
  list: DtLeaveDetail = new DtLeaveDetail();
  review_num: DtReviewCount = new DtReviewCount();
  review_list: DtReviewItem[] = [];
  nextTeacher: DtTeacherBrief[] = [];
}

export class DtMultiReviewList {
  code: string | number = 0;
  message: string = '';
  review_list: DtReviewItem[] = [];
  list: DtMultiReviewInfo = new DtMultiReviewInfo();
}

export class DtMultiReviewInfo {
  teacher_name: string = '';
  teacher_no: string = '';
  create_time_short: string = '';
}

export class DtTimelineItem {
  primary: string = '';
  subtitle: string = '';
  dotColor: string = '#9E9E9E';
  extra: string = '';
  images: DtAttachment[] = [];
}

export class DtInsertLeaveReq {
  student_no: string = '';
  student_name: string = '';
  leave_type_id: string = '';
  begin_time: string = '';
  end_time: string = '';
  walk_out: number = 0;
  city_out: string = '0';
  province_out: string = '0';
  reason: string = '';
  contact: string = '';
  attachment: string = '';
  location: string = '';
}
