import { ApiClient } from '../common/ApiClient';
import { AppConfig } from '../common/AppConfig';
import { DtMenuItem, DtMenuResp, DtServerResp, DtVerifyResp } from '../model/UserModels';
import { DtCollegeInfo, DtLoginResp, DtVerifyQuestion } from '../model/UserModels';

export class AuthService {
  static async queryServer(schoolCode: string): Promise<DtCollegeInfo> {
    const payload: Record<string, Object> = {
      'action': 'queryServer',
      'id': schoolCode
    };
    const body: string = await ApiClient.postAction(AppConfig.API_SERVER, payload, true);
    const resp: DtServerResp = JSON.parse(body) as DtServerResp;
    const info = new DtCollegeInfo();
    info.id = resp.id === undefined ? '' : resp.id;
    info.name = resp.name === undefined ? '' : resp.name;
    info.server = resp.server === undefined ? '' : resp.server;
    info.captcha = resp.captcha === undefined ? false : resp.captcha;
    return info;
  }

  static async queryVerificationQuestion(): Promise<DtVerifyQuestion> {
    const payload: Record<string, Object> = {
      'action': 'queryVerificationQuestion',
      'client_type': 'App'
    };
    const body: string = await ApiClient.postAction(AppConfig.API_LOGINOUT, payload);
    const resp: DtVerifyResp = JSON.parse(body) as DtVerifyResp;
    const question = new DtVerifyQuestion();
    question.verification_id = resp.verification_id === undefined ? '' : resp.verification_id;
    question.verification_image = resp.verification_image === undefined ? '' : resp.verification_image;
    return question;
  }

  static buildClientExtra(): string {
    const extra: Record<string, string> = {
      'platform': 'HarmonyOS',
      'version': AppConfig.APP_VERSION,
      'uuid': 'harmony-' + Date.now().toString()
    };
    return JSON.stringify(extra);
  }

  static async loginStudent(loginName: string, password: string, verificationId: string,
    verificationAnswer: string): Promise<DtLoginResp> {
    const payload: Record<string, Object> = {
      'action': 'loginStudent',
      'login_name': loginName,
      'password': password,
      'verification_id': verificationId,
      'verification_answer': verificationAnswer,
      'verification_image': '',
      'client_type': 'App',
      'client_ver': AppConfig.APP_VERSION,
      'client_extra': AuthService.buildClientExtra()
    };
    const body: string = await ApiClient.postAction(AppConfig.API_LOGINOUT, payload);
    return JSON.parse(body) as DtLoginResp;
  }

  static async queryMenus(): Promise<DtMenuItem[]> {
    const payload: Record<string, Object> = {
      'action': 'queryMenus'
    };
    const body: string = await ApiClient.postAction(AppConfig.API_USER, payload);
    const resp: DtMenuResp = JSON.parse(body) as DtMenuResp;
    return resp.menus === undefined ? [] : resp.menus;
  }

  static async logout(): Promise<void> {
    const payload: Record<string, Object> = {
      'action': 'logout'
    };
    try {
      await ApiClient.postAction(AppConfig.API_USER, payload);
    } catch (err) {
      // 登出失败不阻塞本地清理
    }
  }
}
