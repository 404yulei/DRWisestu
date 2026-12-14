import { StuInfoService } from '../service/StuInfoService';
import { SessionStore } from '../common/SessionStore';
import { NavHolder } from '../common/NavHolder';
import { ErrHandler } from '../common/ErrHandler';
import { ToastUtil } from '../common/utils/ToastUtil';
import { AppConfig } from '../common/AppConfig';
import { UiStyle } from '../common/UiStyle';
import { SystemBar } from '../common/SystemBar';
import { AmbientBackdrop } from '../components/AmbientBackdrop';
import { ImmersiveTitleBar } from '../components/ImmersiveTitleBar';
import { EmptyView } from '../components/EmptyView';
import { curves } from '@kit.ArkUI';

@Component
export struct AccountPage {
  private navStack: NavPathStack = new NavPathStack();
  @State record: Record<string, Object> = {};
  @State loaded: boolean = false;
  @State loadFailed: boolean = false;
  @State showQr: boolean = false;
  @State qrText: string = '';
  @State qrLoading: boolean = false;
  @State shown: boolean = false;
  @StorageProp('safeTop') safeTop: number = 0;
  @StorageProp('safeBottom') safeBottom: number = 0;

  aboutToAppear(): void {
    SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
  }

  @Builder
  titleBar() {
    ImmersiveTitleBar({ titleText: '账号安全', topInset: this.safeTop })
  }

  private async load(): Promise<void> {
    this.loadFailed = false;
    try {
      const record = await StuInfoService.queryMyInfo();
      this.record = record;
      this.loaded = true;
      setTimeout(() => {
        this.shown = true;
      }, 30);
    } catch (err) {
      this.loadFailed = true;
      ErrHandler.handle(err);
    }
  }

  private pick(key: string): string {
    const raw: Object | undefined = this.record[key];
    if (raw === undefined || raw === null) {
      return '';
    }
    const text: string = String(raw);
    if (text === 'undefined' || text === 'null') {
      return '';
    }
    return text;
  }

  private userName(): string {
    const fromRecord: string = this.pick('name');
    if (fromRecord.length > 0) {
      return fromRecord;
    }
    return SessionStore.userInfo === null ? '学生' : SessionStore.userInfo.name;
  }

  private userNo(): string {
    const fromRecord: string = this.pick('login_name');
    if (fromRecord.length > 0) {
      return fromRecord;
    }
    return SessionStore.userInfo === null ? '-' : SessionStore.userInfo.login_name;
  }

  private mobText(): string {
    const mob: string = this.pick('mob');
    return mob.length > 0 ? mob : '未绑定';
  }

  private wxText(): string {
    const raw: Object | undefined = this.record['wx_userinfo'];
    if (raw === undefined || raw === null) {
      return '未绑定';
    }
    const asText: string = String(raw);
    if (asText.length === 0 || asText === 'undefined' || asText === 'null' || asText.indexOf('404') >= 0) {
      return '未绑定';
    }
    try {
      const parsed: Record<string, Object> = JSON.parse(asText) as Record<string, Object>;
      return this.wxNameFrom(parsed);
    } catch (err) {
      const wx: Record<string, Object> = raw as Record<string, Object>;
      return this.wxNameFrom(wx);
    }
  }

  private wxNameFrom(wx: Record<string, Object>): string {
    const nickname: Object | undefined = wx['nickname'];
    if (nickname === undefined || nickname === null) {
      return '已绑定';
    }
    const text: string = String(nickname);
    if (text.length === 0 || text === 'undefined' || text === 'null' || text.indexOf('404') >= 0) {
      return '未绑定';
    }
    return text;
  }

  private async openQr(): Promise<void> {
    if (this.qrLoading) {
      return;
    }
    this.qrLoading = true;
    try {
      const text = await StuInfoService.queryQrCode();
      if (text.length > 0) {
        this.qrText = text;
        this.showQr = true;
        SystemBar.setContentColor(this.getUIContext().getHostContext(), true);
      } else {
        ToastUtil.error('二维码获取失败');
      }
    } catch (err) {
      ErrHandler.handle(err);
    }
    this.qrLoading = false;
  }

  private closeQr(): void {
    this.showQr = false;
    SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
  }

  private confirmLogout(): void {
    AlertDialog.show({
      title: '确认',
      message: '是否退出当前帐号？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '确认',
        fontColor: '#E53935',
        action: () => {
          this.doLogout();
        }
      }
    });
  }

  private doLogout(): void {
    SessionStore.clear();
    NavHolder.clearAll();
    AppStorage.setOrCreate('isLogged', false);
    AppStorage.setOrCreate('userName', '');
  }

  private readonlyToast(): void {
    if (!AppConfig.MOCK_ENABLED && AppConfig.READ_ONLY) {
      ToastUtil.error('只读联调模式：已禁止修改真实数据');
    } else {
      ToastUtil.info('功能开发中');
    }
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.TopStart }) {
        AmbientBackdrop()

        Column() {
          Scroll() {
            Column() {
              this.identityCard()
              if (this.loaded) {
                this.securityCard()
                this.actionCard()
              } else if (this.loadFailed) {
                Column() {
                  EmptyView({ msg: '加载失败，点击重试', loading: false })
                }
                .width('100%')
                .onClick(() => {
                  this.load();
                })
              } else {
                Column() {
                  LoadingProgress().width(32).height(32).color(UiStyle.PRIMARY)
                }
                .width('100%')
                .padding({ top: 40, bottom: 40 })
              }
            }
            .padding({ left: 16, right: 16, top: 8, bottom: 24 })
          }
          .layoutWeight(1)
          .align(Alignment.Top)
        }
        .width('100%')
        .height('100%')
        .padding({ bottom: this.safeBottom })

        if (this.showQr) {
          this.qrOverlay()
        }
      }
      .width('100%')
      .height('100%')
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    }
    .hideBackButton(true)
    .title({
      builder: this.titleBar,
      height: 56 + this.safeTop
    }, {
      barStyle: BarStyle.STANDARD,
      backgroundBlurStyle: BlurStyle.Thick
    })
    .backgroundColor(UiStyle.PAGE_BOTTOM)
    .onReady((ctx: NavDestinationContext) => {
      this.navStack = ctx.pathStack;
    })
    .onShown(() => {
      this.load();
    })
    .onHidden(() => {
      this.closeQr();
    })
  }

  @Builder
  identityCard() {
    Row() {
      Column() {
        Text(this.userName().length > 0 ? this.userName().substring(0, 1) : '我')
          .fontSize(24)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Bold)
      }
      .width(60)
      .height(60)
      .justifyContent(FlexAlign.Center)
      .borderRadius(20)
      .backgroundColor(UiStyle.PRIMARY)
      .shadow({ radius: 14, color: UiStyle.GLOW_BLUE, offsetY: 6 })

      Column() {
        Text(this.userName())
          .fontSize(19)
          .fontColor(UiStyle.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Text(this.userNo())
          .fontSize(13)
          .fontColor(UiStyle.TEXT_HINT)
          .margin({ top: 6 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 14 })
    }
    .width('100%')
    .padding(18)
    .backgroundColor(UiStyle.GLASS_CARD_STRONG)
    .backgroundBlurStyle(BlurStyle.Thin)
    .borderRadius(UiStyle.RADIUS_HERO)
    .border({ width: 1, color: UiStyle.GLASS_BORDER })
    .shadow({ radius: 20, color: UiStyle.SHADOW_CARD, offsetY: 10 })
    .opacity(this.shown ? 1 : 0)
    .translate({ y: this.shown ? 0 : 20 })
    .animation({ duration: 420, curve: curves.springMotion(0.42, 0.82) })
  }

  @Builder
  securityCard() {
    Column() {
      Text('账号信息').fontSize(15).fontColor(UiStyle.TEXT_PRIMARY).fontWeight(FontWeight.Bold)
        .width('100%').margin({ bottom: 4 })
      this.infoRow('学号', this.userNo())
      this.infoRow('手机号', this.mobText())
      this.infoRow('微信', this.wxText())
    }
    .width('100%')
    .padding(16)
    .backgroundColor(UiStyle.GLASS_CARD_STRONG)
    .backgroundBlurStyle(BlurStyle.Thin)
    .borderRadius(UiStyle.RADIUS_CARD)
    .border({ width: 1, color: UiStyle.GLASS_BORDER })
    .shadow({ radius: 18, color: UiStyle.SHADOW_CARD, offsetY: 8 })
    .margin({ top: 12 })
    .opacity(this.shown ? 1 : 0)
    .translate({ y: this.shown ? 0 : 20 })
    .animation({ duration: 420, delay: 70, curve: curves.springMotion(0.42, 0.82) })
  }

  @Builder
  actionCard() {
    Column() {
      this.actionRow('我的二维码', true, () => {
        this.openQr();
      })
      this.divider()
      this.actionRow('修改密码', false, () => {
        this.readonlyToast();
      })
      this.divider()
      this.actionRow('绑定手机', false, () => {
        this.readonlyToast();
      })
      this.divider()
      Row() {
        Text('退出当前帐号').fontSize(15).fontColor('#E53935').layoutWeight(1)
      }
      .width('100%')
      .height(52)
      .onClick(() => {
        this.confirmLogout();
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
    .backgroundColor(UiStyle.GLASS_CARD_STRONG)
    .backgroundBlurStyle(BlurStyle.Thin)
    .borderRadius(UiStyle.RADIUS_CARD)
    .border({ width: 1, color: UiStyle.GLASS_BORDER })
    .shadow({ radius: 18, color: UiStyle.SHADOW_CARD, offsetY: 8 })
    .margin({ top: 12 })
    .opacity(this.shown ? 1 : 0)
    .translate({ y: this.shown ? 0 : 20 })
    .animation({ duration: 420, delay: 130, curve: curves.springMotion(0.42, 0.82) })
  }

  @Builder
  infoRow(label: string, value: string) {
    Row() {
      Text(label).fontSize(13).fontColor(UiStyle.TEXT_HINT).width(80)
      Text(value).fontSize(13).fontColor('#333333').layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 7, bottom: 7 })
  }

  @Builder
  actionRow(label: string, highlight: boolean, action: () => void) {
    Row() {
      Text(label)
        .fontSize(15)
        .fontColor(highlight ? UiStyle.PRIMARY : UiStyle.TEXT_PRIMARY)
        .layoutWeight(1)
      Text('›').fontSize(18).fontColor('#C0C0C0')
    }
    .width('100%')
    .height(52)
    .onClick(() => {
      action();
    })
  }

  @Builder
  divider() {
    Divider().color('#1A000000')
  }

  @Builder
  qrOverlay() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#66000000')
        .onClick(() => {
          this.closeQr();
        })

      Column() {
        Text('我的二维码').fontSize(17).fontColor(UiStyle.TEXT_PRIMARY).fontWeight(FontWeight.Bold)
        QRCode(this.qrText)
          .width(240)
          .height(240)
          .color('#1A1A1A')
          .backgroundColor('#FFFFFF')
          .margin({ top: 16 })
        Text('向门岗或教师出示此码')
          .fontSize(12)
          .fontColor(UiStyle.TEXT_HINT)
          .margin({ top: 10 })
        Button('关闭')
          .width('100%')
          .height(44)
          .margin({ top: 16 })
          .fontColor(UiStyle.PRIMARY)
          .backgroundColor('#1A1976D2')
          .borderRadius(UiStyle.RADIUS_BUTTON)
          .onClick(() => {
            this.closeQr();
          })
      }
      .padding(20)
      .width(300)
      .backgroundColor('#F2FFFFFF')
      .backgroundBlurStyle(BlurStyle.Thick)
      .borderRadius(24)
      .border({ width: 1, color: UiStyle.GLASS_BORDER })
      .shadow({ radius: 32, color: UiStyle.SHADOW_FLOAT, offsetY: 16 })
      .transition(TransitionEffect.scale({ x: 0.92, y: 0.92 })
        .combine(TransitionEffect.OPACITY)
        .animation({ duration: 220, curve: Curve.EaseOut }))
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .transition(TransitionEffect.OPACITY.animation({ duration: 180 }))
  }
}
