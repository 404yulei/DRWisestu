import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { DtMenuItem, DtUserInfo } from '../model/UserModels';

const STORE_NAME: string = 'wisestu_session';

export class SessionStore {
  private static store: preferences.Preferences | null = null;
  private static initPromise: Promise<void> | null = null;

  static server: string = '';
  static collegeId: string = '';
  static collegeName: string = '';
  static captcha: boolean = false;
  static jwt: string = '';
  static counsellorLabel: string = '';
  static userInfo: DtUserInfo | null = null;
  static menus: DtMenuItem[] = [];
  static loginNameList: string[] = [];
  static serverList: string[] = [];

  static ensureReady(context: common.Context): Promise<void> {
    if (SessionStore.initPromise === null) {
      SessionStore.initPromise = SessionStore.doInit(context);
    }
    return SessionStore.initPromise;
  }

  static isLoggedIn(): boolean {
    return SessionStore.userInfo !== null;
  }

  private static async doInit(context: common.Context): Promise<void> {
    SessionStore.store = await preferences.getPreferences(context, STORE_NAME);
    const prefs: preferences.Preferences = SessionStore.store;
    SessionStore.server = String(await prefs.get('server', ''));
    SessionStore.collegeId = String(await prefs.get('collegeId', ''));
    SessionStore.collegeName = String(await prefs.get('collegeName', ''));
    SessionStore.captcha = String(await prefs.get('captcha', 'false')) === 'true';
    SessionStore.jwt = String(await prefs.get('jwt', ''));
    SessionStore.counsellorLabel = String(await prefs.get('counsellorLabel', ''));
    const userStr: string = String(await prefs.get('userinfo', ''));
    if (userStr.length > 0) {
      try {
        SessionStore.userInfo = JSON.parse(userStr) as DtUserInfo;
      } catch (err) {
        SessionStore.userInfo = null;
      }
    }
    const menuStr: string = String(await prefs.get('menu', ''));
    if (menuStr.length > 0) {
      try {
        SessionStore.menus = JSON.parse(menuStr) as DtMenuItem[];
      } catch (err) {
        SessionStore.menus = [];
      }
    }
    const loginNames: string = String(await prefs.get('loginNameList', ''));
    if (loginNames.length > 0) {
      try {
        SessionStore.loginNameList = JSON.parse(loginNames) as string[];
      } catch (err) {
        SessionStore.loginNameList = [];
      }
    }
    const servers: string = String(await prefs.get('serverList', ''));
    if (servers.length > 0) {
      try {
        SessionStore.serverList = JSON.parse(servers) as string[];
      } catch (err) {
        SessionStore.serverList = [];
      }
    }
    await SessionStore.persistAll();
  }

  private static async persistAll(): Promise<void> {
    if (SessionStore.store === null) {
      return;
    }
    const prefs: preferences.Preferences = SessionStore.store;
    await prefs.put('server', SessionStore.server);
    await prefs.put('collegeId', SessionStore.collegeId);
    await prefs.put('collegeName', SessionStore.collegeName);
    await prefs.put('captcha', SessionStore.captcha ? 'true' : 'false');
    await prefs.put('jwt', SessionStore.jwt);
    await prefs.put('counsellorLabel', SessionStore.counsellorLabel);
    await prefs.put('userinfo', SessionStore.userInfo === null ? '' : JSON.stringify(SessionStore.userInfo));
    await prefs.put('menu', JSON.stringify(SessionStore.menus));
    await prefs.put('loginNameList', JSON.stringify(SessionStore.loginNameList));
    await prefs.put('serverList', JSON.stringify(SessionStore.serverList));
    await prefs.flush();
  }

  static setCollege(id: string, name: string, server: string, captcha: boolean): void {
    SessionStore.collegeId = id;
    SessionStore.collegeName = name;
    SessionStore.server = server;
    SessionStore.captcha = captcha;
    if (server.length > 0 && SessionStore.serverList.indexOf(id) < 0) {
      SessionStore.serverList.push(id);
    }
    SessionStore.persistAll();
  }

  static resetCollege(): void {
    SessionStore.collegeId = '';
    SessionStore.collegeName = '';
    SessionStore.server = '';
    SessionStore.captcha = false;
    SessionStore.persistAll();
  }

  static setJwt(token: string): void {
    if (token.length === 0) {
      return;
    }
    SessionStore.jwt = token;
    SessionStore.persistAll();
  }

  static applyLogin(user: DtUserInfo, menus: DtMenuItem[], counsellorLabel: string, captcha: boolean): void {
    SessionStore.userInfo = user;
    SessionStore.menus = menus;
    SessionStore.counsellorLabel = counsellorLabel;
    SessionStore.captcha = captcha;
    if (user.login_name.length > 0 && SessionStore.loginNameList.indexOf(user.login_name) < 0) {
      SessionStore.loginNameList.push(user.login_name);
    }
    SessionStore.persistAll();
  }

  static updateMenus(menus: DtMenuItem[]): void {
    SessionStore.menus = menus;
    SessionStore.persistAll();
  }

  static clear(): void {
    SessionStore.jwt = '';
    SessionStore.userInfo = null;
    SessionStore.menus = [];
    SessionStore.counsellorLabel = '';
    SessionStore.persistAll();
  }
}
