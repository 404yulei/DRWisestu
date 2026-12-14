import { promptAction } from '@kit.ArkUI';

export class ToastUtil {
  static success(message: string): void {
    promptAction.showToast({ message: message, duration: 2000, backgroundColor: '#4CAF50', textColor: '#FFFFFF' });
  }

  static error(message: string): void {
    if (message.length === 0) {
      message = '操作失败';
    }
    promptAction.showToast({ message: message, duration: 2500, backgroundColor: '#E53935', textColor: '#FFFFFF' });
  }

  static info(message: string): void {
    promptAction.showToast({ message: message, duration: 2000 });
  }
}
