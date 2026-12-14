import { http } from '@kit.NetworkKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AppConfig } from './AppConfig';
import { MockServer } from './MockServer';
import { SessionStore } from './SessionStore';
import { ApiBusinessError, ApiEnvelope } from '../model/ApiResponse';

const API_DOMAIN: number = 0x0001;

export class ApiClient {
  static async postAction(path: string, payload: Record<string, Object>, absolute: boolean = false): Promise<string> {
    const action: string = String(payload['action'] ?? '');
    hilog.info(API_DOMAIN, 'WiseStuApi', 'req action=%{public}s path=%{public}s token=%{public}s', action, path,
      SessionStore.jwt.length > 0 ? 'yes' : 'no');
    if (AppConfig.isWriteBlocked(action)) {
      throw new ApiBusinessError('READONLY', '只读联调模式：已阻止真实数据提交（' + action + '）');
    }
    if (AppConfig.MOCK_ENABLED) {
      const mockResult: string | null = MockServer.handle(path, action, payload);
      if (mockResult !== null) {
        return ApiClient.processResult(mockResult);
      }
    }
    let url: string = path;
    if (absolute) {
      url = AppConfig.PORTAL_URL + path;
    } else {
      url = SessionStore.server + path;
    }
    const httpRequest = http.createHttp();
    try {
      const header: Record<string, string> = {
        'Content-Type': 'application/json',
        'App-Version': AppConfig.APP_VERSION
      };
      if (SessionStore.jwt.length > 0) {
        header['Authorization'] = SessionStore.jwt;
      }
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.POST,
        header: header,
        extraData: JSON.stringify(payload),
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 15000,
        readTimeout: 20000
      });
      const newToken: string = ApiClient.readToken(response.header);
      if (newToken.length > 0) {
        SessionStore.setJwt(newToken);
      }
      if (response.responseCode !== http.ResponseCode.OK) {
        throw new ApiBusinessError(String(response.responseCode), '服务器出现错误');
      }
      const body: string = String(response.result ?? '');
      return ApiClient.processResult(body);
    } finally {
      httpRequest.destroy();
    }
  }

  private static readToken(headerValue: Object): string {
    try {
      const header: Record<string, string> = headerValue as Record<string, string>;
      const token: string | undefined = header['token'];
      if (token === undefined) {
        return '';
      }
      return token;
    } catch (err) {
      return '';
    }
  }

  private static processResult(body: string): string {
    const env: ApiEnvelope = JSON.parse(body) as ApiEnvelope;
    const code: string = String(env.code);
    const message: string = env.message ? String(env.message) : '';
    hilog.info(API_DOMAIN, 'WiseStuApi', 'resp code=%{public}s msg=%{public}s', code, message);
    if (code === '0') {
      return body;
    }
    if (code === '401') {
      throw new ApiBusinessError('401', message.length > 0 ? message : '会话已过期，请重新登录');
    }
    if (code === '901') {
      throw new ApiBusinessError('901', message.length > 0 ? message : '需要更新版本');
    }
    throw new ApiBusinessError(code, message);
  }
}
