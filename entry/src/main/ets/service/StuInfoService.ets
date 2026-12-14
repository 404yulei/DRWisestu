import { hilog } from '@kit.PerformanceAnalysisKit';
import { ApiClient } from '../common/ApiClient';
import { AppConfig } from '../common/AppConfig';
import { DtQrCodeResp } from '../model/ModuleModels';

export class StuInfoService {
  static async queryMyInfo(): Promise<Record<string, Object>> {
    const payload: Record<string, Object> = {
      'action': 'queryMyStuInfo'
    };
    const body: string = await ApiClient.postAction(AppConfig.API_STU_INFO, payload);
    const env: Record<string, Object> = JSON.parse(body) as Record<string, Object>;
    const raw: Object | undefined = env['result'];
    if (raw === undefined || raw === null) {
      return {};
    }
    const record: Record<string, Object> = raw as Record<string, Object>;
    hilog.info(0x0001, 'WiseStuApi', 'stuInfoKeys=%{public}s', Object.keys(record).join(','));
    return record;
  }

  static async queryQrCode(): Promise<string> {
    const payload: Record<string, Object> = {
      'action': 'queryUserQrCode'
    };
    const body: string = await ApiClient.postAction(AppConfig.API_USER, payload);
    const resp: DtQrCodeResp = JSON.parse(body) as DtQrCodeResp;
    return resp.qrcode ? resp.qrcode : '';
  }
}
