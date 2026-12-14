import { DtAttachment } from '../model/LeaveModels';
import { DtNoticeDetail } from '../model/ModuleModels';
import { NoticeService } from '../service/NoticeService';
import { SessionStore } from '../common/SessionStore';
import { ErrHandler } from '../common/ErrHandler';
import { ToastUtil } from '../common/utils/ToastUtil';
import { HtmlUtil } from '../common/utils/HtmlUtil';
import { AppConfig } from '../common/AppConfig';
import { UiStyle } from '../common/UiStyle';
import { SystemBar } from '../common/SystemBar';
import { AmbientBackdrop } from '../components/AmbientBackdrop';
import { ImmersiveTitleBar } from '../components/ImmersiveTitleBar';
import { EmptyView } from '../components/EmptyView';
import { curves } from '@kit.ArkUI';

@Component
export struct NoticeDetailPage {
  private navStack: NavPathStack = new NavPathStack();
  private noticeId: number = 0;
  @State detail: DtNoticeDetail = new DtNoticeDetail();
  @State loaded: boolean = false;
  @State loadFailed: boolean = false;
  @State showBigPic: boolean = false;
  @State bigPicUrl: string = '';
  @State shown: boolean = false;
  @State btnPressed: boolean = false;
  @StorageProp('safeTop') safeTop: number = 0;
  @StorageProp('safeBottom') safeBottom: number = 0;

  aboutToAppear(): void {
    SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
  }

  @Builder
  titleBar() {
    ImmersiveTitleBar({ titleText: '通知详情', topInset: this.safeTop })
  }

  private async load(): Promise<void> {
    if (this.noticeId <= 0) {
      return;
    }
    this.loadFailed = false;
    try {
      const detail = await NoticeService.getDetail(this.noticeId);
      this.detail = detail;
      this.loaded = true;
      setTimeout(() => {
        this.shown = true;
      }, 30);
    } catch (err) {
      this.loadFailed = true;
      ErrHandler.handle(err);
    }
  }

  private openBig(url: string): void {
    this.bigPicUrl = url;
    this.showBigPic = true;
    SystemBar.setContentColor(this.getUIContext().getHostContext(), true);
  }

  private closeBig(): void {
    this.showBigPic = false;
    SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
  }

  private contentText(): string {
    return HtmlUtil.strip(this.detail.detail);
  }

  private imageSrc(attachment: DtAttachment): string {
    if (attachment.link.length > 0) {
      if (attachment.link.indexOf('http') === 0) {
        return attachment.link;
      }
      return SessionStore.server + attachment.link;
    }
    return '';
  }

  private isImage(attachment: DtAttachment): boolean {
    const name: string = (attachment.srcname.length > 0 ? attachment.srcname : attachment.link).toLowerCase();
    return name.indexOf('.jpg') >= 0 || name.indexOf('.jpeg') >= 0 || name.indexOf('.png') >= 0 ||
      name.indexOf('.gif') >= 0;
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.TopStart }) {
        AmbientBackdrop()

        Column() {
          Scroll() {
            Column() {
              if (this.loaded) {
                this.headerCard()
                this.contentCard()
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
                  LoadingProgress().width(40).height(40).color(UiStyle.PRIMARY)
                }
                .width('100%')
                .padding({ top: 100 })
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

        if (this.showBigPic) {
          this.bigPicOverlay()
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
      const param: Object = ctx.pathInfo.param as Object;
      this.noticeId = Number(param);
    })
    .onShown(() => {
      this.load();
    })
    .onHidden(() => {
      this.closeBig();
    })
  }

  @Builder
  headerCard() {
    Column() {
      Row() {
        if (this.detail.notice_priority_name.length > 0) {
          Text(this.detail.notice_priority_name)
            .fontSize(11)
            .fontColor('#FFFFFF')
            .backgroundColor(UiStyle.PRIMARY)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .borderRadius(6)
        }
        Blank()
        if (this.detail.publish_time.length > 0) {
          Text(this.detail.publish_time).fontSize(12).fontColor(UiStyle.TEXT_HINT)
        }
      }
      .width('100%')

      Text(this.detail.title)
        .fontSize(19)
        .fontColor(UiStyle.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .width('100%')
        .margin({ top: 10 })

      if (this.detail.dep_name.length > 0) {
        Text('发布单位：' + this.detail.dep_name)
          .fontSize(12)
          .fontColor(UiStyle.TEXT_HINT)
          .width('100%')
          .margin({ top: 8 })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(UiStyle.GLASS_CARD_STRONG)
    .backgroundBlurStyle(BlurStyle.Thin)
    .borderRadius(UiStyle.RADIUS_CARD)
    .border({ width: 1, color: UiStyle.GLASS_BORDER })
    .shadow({ radius: 18, color: UiStyle.SHADOW_CARD, offsetY: 8 })
    .opacity(this.shown ? 1 : 0)
    .translate({ y: this.shown ? 0 : 20 })
    .animation({ duration: 420, curve: curves.springMotion(0.42, 0.82) })
  }

  @Builder
  contentCard() {
    Column() {
      if (this.contentText().length > 0) {
        Text(this.contentText())
          .fontSize(15)
          .fontColor('#333333')
          .lineHeight(24)
          .width('100%')
      } else {
        Text('暂无正文内容').fontSize(14).fontColor(UiStyle.TEXT_HINT).width('100%')
      }

      if (this.detail.attachment.length > 0) {
        Text('附件').fontSize(14).fontColor(UiStyle.TEXT_PRIMARY).fontWeight(FontWeight.Bold)
          .width('100%').margin({ top: 16, bottom: 8 })
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.detail.attachment, (att: DtAttachment, index: number) => {
            if (this.isImage(att)) {
              Image(this.imageSrc(att))
                .width(120)
                .height(120)
                .objectFit(ImageFit.Cover)
                .borderRadius(10)
                .margin({ right: 8, top: 8 })
                .onClick(() => {
                  this.openBig(this.imageSrc(att));
                })
            } else {
              Row() {
                Text(att.srcname.length > 0 ? att.srcname : '附件')
                  .fontSize(13)
                  .fontColor(UiStyle.PRIMARY)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .padding({ left: 12, right: 12, top: 10, bottom: 10 })
              .backgroundColor('#66FFFFFF')
              .borderRadius(10)
              .margin({ right: 8, top: 8 })
            }
          }, (att: DtAttachment, index: number) => att.link + index.toString())
        }
        .width('100%')
      }

      if (this.detail.confirm_flag === 1) {
        if (this.detail.confirm_time.length > 0) {
          Text('已确认阅读：' + this.detail.confirm_time)
            .fontSize(13)
            .fontColor('#2E7D32')
            .width('100%')
            .margin({ top: 18 })
        } else {
          Button('确认阅读')
            .width('100%')
            .height(46)
            .margin({ top: 18 })
            .fontSize(15)
            .fontColor('#FFFFFF')
            .backgroundColor(UiStyle.PRIMARY)
            .scale({ x: this.btnPressed ? 0.97 : 1, y: this.btnPressed ? 0.97 : 1 })
            .animation({ duration: 240, curve: curves.springMotion(0.3, 0.9) })
            .onTouch((event: TouchEvent) => {
              if (event.type === TouchType.Down) {
                this.btnPressed = true;
              } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                this.btnPressed = false;
              }
            })
            .onClick(() => {
              if (!AppConfig.MOCK_ENABLED && AppConfig.READ_ONLY) {
                ToastUtil.error('只读联调模式：已禁止提交真实确认');
              } else {
                ToastUtil.info('确认功能开发中');
              }
            })
        }
      }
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
    .animation({ duration: 420, delay: 80, curve: curves.springMotion(0.42, 0.82) })
  }

  @Builder
  bigPicOverlay() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#000000')
      Image(this.bigPicUrl)
        .width('100%')
        .objectFit(ImageFit.Contain)
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .onClick(() => {
      this.closeBig();
    })
  }
}
