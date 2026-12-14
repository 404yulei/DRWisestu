import { DtApplyDetail, DtApplyNavParam, DtInfoResultItem } from '../model/ModuleModels';
import { ApplyService } from '../service/ApplyService';
import { ErrHandler } from '../common/ErrHandler';
import { HtmlUtil } from '../common/utils/HtmlUtil';
import { UiStyle } from '../common/UiStyle';
import { SystemBar } from '../common/SystemBar';
import { AmbientBackdrop } from '../components/AmbientBackdrop';
import { ImmersiveTitleBar } from '../components/ImmersiveTitleBar';
import { EmptyView } from '../components/EmptyView';
import { curves } from '@kit.ArkUI';

@Component
export struct SignupDetailPage {
  private navStack: NavPathStack = new NavPathStack();
  private applyId: number = 0;
  private applyType: string = 'S';
  private batchNo: number = 0;
  @State detail: DtApplyDetail = new DtApplyDetail();
  @State loaded: boolean = false;
  @State loadFailed: boolean = false;
  @State shown: boolean = false;
  @StorageProp('safeTop') safeTop: number = 0;
  @StorageProp('safeBottom') safeBottom: number = 0;

  aboutToAppear(): void {
    SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
  }

  @Builder
  titleBar() {
    ImmersiveTitleBar({ titleText: '报名详情', topInset: this.safeTop })
  }

  private async load(): Promise<void> {
    if (this.applyId <= 0) {
      return;
    }
    this.loadFailed = false;
    try {
      const detail = await ApplyService.getDetail(this.applyId, this.applyType, this.batchNo);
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

  private timeText(): string {
    const begin: string = this.detail.begin_time.length > 0 ? this.detail.begin_time : '-';
    const end: string = this.detail.end_time.length > 0 ? this.detail.end_time : '-';
    return begin + ' 至 ' + end;
  }

  private contentText(): string {
    return HtmlUtil.strip(this.detail.detail);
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
                if (this.contentText().length > 0) {
                  this.contentCard()
                }
                this.infoCard()
                this.readonlyNote()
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
      const param: DtApplyNavParam = ctx.pathInfo.param as DtApplyNavParam;
      if (param) {
        this.applyId = param.id;
        this.applyType = param.applyType.length > 0 ? param.applyType : 'S';
        this.batchNo = param.batchNo;
      }
    })
    .onShown(() => {
      this.load();
    })
  }

  @Builder
  headerCard() {
    Column() {
      Row() {
        Text(this.detail.title.length > 0 ? this.detail.title : '未命名活动')
          .fontSize(19)
          .fontColor(UiStyle.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
        Text(this.detail.apply_time.length > 0 ? '已报名' : '未报名')
          .fontSize(11)
          .fontColor(this.detail.apply_time.length > 0 ? '#2E7D32' : '#8A8A8E')
          .backgroundColor(this.detail.apply_time.length > 0 ? '#1A2E7D32' : '#1A8A8A8E')
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .borderRadius(6)
          .margin({ left: 8 })
      }
      .width('100%')

      if (this.detail.tea_name.length > 0) {
        Text('发布教师：' + this.detail.tea_name)
          .fontSize(13)
          .fontColor(UiStyle.TEXT_SECONDARY)
          .width('100%')
          .margin({ top: 10 })
      }
      Text('活动时间：' + this.timeText())
        .fontSize(13)
        .fontColor(UiStyle.TEXT_SECONDARY)
        .width('100%')
        .margin({ top: 6 })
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
      Text('活动详情')
        .fontSize(15)
        .fontColor(UiStyle.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .width('100%')
        .margin({ bottom: 8 })
      Text(this.contentText())
        .fontSize(14)
        .fontColor('#333333')
        .lineHeight(23)
        .width('100%')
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
  infoCard() {
    Column() {
      Text('报名信息')
        .fontSize(15)
        .fontColor(UiStyle.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .width('100%')
        .margin({ bottom: 8 })
      if (this.detail.info_result.length === 0) {
        Text(this.detail.apply_time.length > 0 ? '暂无已填写信息' : '尚未报名，暂无填写信息')
          .fontSize(13)
          .fontColor(UiStyle.TEXT_HINT)
          .width('100%')
      } else {
        ForEach(this.detail.info_result, (item: DtInfoResultItem, index: number) => {
          Row() {
            Text(item.label.length > 0 ? item.label + '：' : '')
              .fontSize(13)
              .fontColor(UiStyle.TEXT_HINT)
            Text(item.value.length > 0 ? item.value : '-')
              .fontSize(13)
              .fontColor('#333333')
              .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
          .padding({ top: 6, bottom: 6 })
        }, (item: DtInfoResultItem, index: number) => index.toString() + '_' + item.label)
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
    .animation({ duration: 420, delay: 130, curve: curves.springMotion(0.42, 0.82) })
  }

  @Builder
  readonlyNote() {
    Row() {
      Text('只读联调模式：在线报名填写与提交已禁用，仅可查看')
        .fontSize(12)
        .fontColor('#B26A00')
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#D9FFF7E6')
    .backgroundBlurStyle(BlurStyle.Thin)
    .borderRadius(12)
    .margin({ top: 12 })
    .opacity(this.shown ? 1 : 0)
    .translate({ y: this.shown ? 0 : 16 })
    .animation({ duration: 420, delay: 190, curve: curves.springMotion(0.42, 0.82) })
  }
}
