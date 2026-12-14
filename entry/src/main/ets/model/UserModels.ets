export class DtMenuColor {
  background: string = '';
  text: string = '';
  backgroundValue: string = '';
}

export class DtMenuItem {
  id: string = '';
  title: string = '';
  icon: string = '';
  link: string = '';
  domain: string = '';
  color: DtMenuColor = new DtMenuColor();
  view_permit: boolean = true;
  edit_permit: boolean = true;
}

export class DtUserInfo {
  login_name: string = '';
  name: string = '';
  role_type: string = '';
  role_id: string = '';
  dep_no: string = '';
}

export class DtCollegeInfo {
  id: string = '';
  name: string = '';
  server: string = '';
  captcha: boolean = false;
}

export class DtVerifyQuestion {
  verification_id: string = '';
  verification_image: string = '';
}

export class DtLoginResp {
  code: string | number = 0;
  message: string = '';
  user: DtUserInfo = new DtUserInfo();
  menus: DtMenuItem[] = [];
  counsellorLabel: string = '';
  captcha: boolean = false;
  compelMob: number = 0;
}

export class DtServerResp {
  code: string | number = 0;
  message: string = '';
  id: string = '';
  name: string = '';
  server: string = '';
  captcha: boolean = false;
}

export class DtVerifyResp {
  code: string | number = 0;
  message: string = '';
  verification_id: string = '';
  verification_image: string = '';
}

export class DtMenuResp {
  code: string | number = 0;
  message: string = '';
  menus: DtMenuItem[] = [];
}
