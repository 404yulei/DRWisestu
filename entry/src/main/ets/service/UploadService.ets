import { http } from '@kit.NetworkKit';
import { AppConfig } from '../common/AppConfig';
import { MockServer } from '../common/MockServer';
import { SessionStore } from '../common/SessionStore';
import { DtAttachment } from '../model/LeaveModels';
import { ApiBusinessError } from '../model/ApiResponse';

export class UploadService {
  static async uploadImage(uri: string, displayName: string): Promise<DtAttachment> {
    if (AppConfig.MOCK_ENABLED) {
      const mock: DtAttachment = JSON.parse(MockServer.uploadMock()) as DtAttachment;
      mock.localUri = uri;
      if (displayName.length > 0) {
        mock.srcname = displayName;
      }
      return mock;
    }
    if (AppConfig.READ_ONLY) {
      throw new ApiBusinessError('READONLY', '只读联调模式：已阻止上传真实附件');
    }
    const url: string = SessionStore.server + AppConfig.FILE_UPLOADER;
    const httpRequest = http.createHttp();
    try {
      const header: Record<string, string> = {
        'App-Version': AppConfig.APP_VERSION
      };
      if (SessionStore.jwt.length > 0) {
        header['Authorization'] = SessionStore.jwt;
      }
      const multiForm: Array<http.MultiFormData> = [{
        name: 'file',
        contentType: 'image/*',
        remoteFileName: displayName,
        filePath: uri
      }];
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.POST,
        header: header,
        multiFormDataList: multiForm,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 20000,
        readTimeout: 60000
      });
      const body: string = String(response.result ?? '');
      const attachment: DtAttachment = JSON.parse(body) as DtAttachment;
      const link: string = attachment.link === undefined ? '' : attachment.link;
      if (link.length === 0) {
        throw new ApiBusinessError('-1', '照片上传失败，无法继续！');
      }
      attachment.localUri = uri;
      return attachment;
    } finally {
      httpRequest.destroy();
    }
  }
}
