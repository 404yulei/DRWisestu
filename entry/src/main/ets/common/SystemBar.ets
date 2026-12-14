import { common } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';

export class SystemBar {
  static setContentColor(context: common.Context | undefined, lightContent: boolean): void {
    if (context === undefined) {
      return;
    }
    const color: string = lightContent ? '#FFFFFF' : '#000000';
    window.getLastWindow(context).then((win: window.Window) => {
      win.setWindowSystemBarProperties({
        statusBarColor: '#00000000',
        statusBarContentColor: color,
        navigationBarColor: '#00000000',
        navigationBarContentColor: color
      }).catch(() => {
      });
    }).catch(() => {
    });
  }
}
