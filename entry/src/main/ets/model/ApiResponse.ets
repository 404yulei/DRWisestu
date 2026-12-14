export class ApiEnvelope {
  code: string | number = 0;
  message: string = '';
}

export class ApiBusinessError extends Error {
  code: string = '';

  constructor(code: string, message: string) {
    super(message);
    this.code = code;
  }
}

export class PagedInfo {
  pageNum: number = 1;
  pageSize: number = 30;
  rowCount: number = 0;
  pageCount: number = 0;
  startIndex: number = 0;
  endIndex: number = 0;
}
