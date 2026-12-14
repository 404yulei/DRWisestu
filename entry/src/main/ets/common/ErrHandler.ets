import { ApiBusinessError } from '../model/ApiResponse';
import { SessionStore } from './SessionStore';
import { NavHolder } from './NavHolder';
import { ToastUtil } from './utils/ToastUtil';

export class ErrHandler {
  static toLogin(): void {
    SessionStore.clear();
    NavHolder.clearAll();
    AppStorage.setOrCreate('isLogged', false);
    AppStorage.setOrCreate('userName', '');
  }

  static handle(err: Object): void {
    if (err instanceof ApiBusinessError) {
      if (err.code === '401') {
        ErrHandler.toLogin();
        ToastUtil.error('会话已过期，请重新登录');
        return;
      }
      ToastUtil.error(err.message);
      return;
    }
    ToastUtil.error('服务器出现错误');
  }
}
