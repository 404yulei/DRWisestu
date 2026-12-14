import { DtApplyItem, DtApplyNavParam } from '../model/ModuleModels';
import { ApplyService } from '../service/ApplyService';
import { ErrHandler } from '../common/ErrHandler';
import { UiStyle } from '../common/UiStyle';
import { SystemBar } from '../common/SystemBar';
import { EmptyView } from '../components/EmptyView';
import { LoadingView } from '../components/LoadingView';
import { AmbientBackdrop } from '../components/AmbientBackdrop';
import { ImmersiveTitleBar } from '../components/ImmersiveTitleBar';
import { curves } from '@kit.ArkUI';

@Component
export struct SignupListPage {
  private navStack: NavPathStack = new NavPathStack();
  private applyType: string = 'S';
  @State items: DtApplyItem[] = [];
  @State pageNum: number = 1;
  @State pageCount: number = 1;
  @State loading: boolean = false;
  @State refreshing: boolean = false;
  @State firstLoaded: boolean = false;
  @State shown: boolean = false;
  @State pressedKey: string = '';
  @StorageProp('safeTop') safeTop: number = 0;
  @StorageProp('safeBottom') safeBottom: number = 0;

  private async reload(): Promise<void> {
    this.loading = true;
    try {
      const page = await ApplyService.getList(this.applyType, 1, 30);
      this.items = page.list;
      this.pageNum = 1;
      this.pageCount = page.pageCount;
      this.firstLoaded = true;
      if (!this.shown) {
        setTimeout(() => {
          this.shown = true;
        }, 40);
      }
    } catch (err) {
      ErrHandler.handle(err);
    }
    this.loading = false;
    this.refreshing = false;
  }

  private async loadMore(): Promise<void> {
    if (this.loading || this.pageNum >= this.pageCount) {
      return;
    }
    this.loading = true;
    const next: number = this.pageNum + 1;
    try {
      const page = await ApplyService.getList(this.applyType, next, 30);
      this.items = this.items.concat(page.list);
      this.pageNum = next;
      this.pageCount = page.pageCount;
    } catch (err) {
      ErrHandler.handle(err);
    }
    this.loading = false;
  }

  private timeText(item: DtApplyItem): string {
    const begin: string = item.begin_time.length > 0 ? item.begin_time : '-';
    const end: string = item.end_time.length > 0 ? item.end_time : '-';
    return begin + ' 至 ' + end;
  }

  aboutToAppear(): void {
    SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
  }

  @Builder
  titleBar() {
    ImmersiveTitleBar({ titleText: '活动报名', topInset: this.safeTop })
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.TopStart }) {
        AmbientBackdrop()

        Column() {
          Refresh({ refreshing: $$this.refreshing }) {
            List({ space: 12 }) {
              ForEach(this.items, (item: DtApplyItem, index: number) => {
                ListItem() {
                  this.applyCard(item)
                }
                .opacity(this.shown ? 1 : 0)
                .translate({ y: this.shown ? 0 : 20 })
                .animation({ duration: 360, delay: index * 45, curve: curves.springMotion(0.4, 0.85) })
              }, (item: DtApplyItem) => item.id.toString() + '_' + item.batch_no.toString())
              if (this.loading && this.items.length === 0) {
                ListItem() {
                  LoadingView({ text: '正在加载活动报名...' })
                }
              }
              if (this.firstLoaded && this.items.length === 0 && !this.loading) {
                ListItem() {
                  EmptyView({ msg: '暂无活动报名', loading: false })
                }
              }
              if (this.items.length > 0) {
                ListItem() {
                  this.footerHint()
                }
              }
            }
            .width('100%')
            .height('100%')
            .padding({ left: 16, right: 16, bottom: 24 })
            .onReachEnd(() => {
              this.loadMore();
            })
          }
          .onRefreshing(() => {
            this.reload();
          })
          .layoutWeight(1)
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
    })
    .onShown(() => {
      this.reload();
    })
  }

  @Builder
  applyCard(item: DtApplyItem) {
    Row() {
      Column() {
        Row() {
          Text(item.title.length > 0 ? item.title : '未命名活动')
            .fontSize(15)
            .fontColor(UiStyle.TEXT_PRIMARY)
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(item.apply_time.length > 0 ? '已报名' : '未报名')
            .fontSize(11)
            .fontColor(item.apply_time.length > 0 ? '#2E7D32' : '#8A8A8E')
            .backgroundColor(item.apply_time.length > 0 ? '#1A2E7D32' : '#1A8A8A8E')
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .borderRadius(6)
            .margin({ left: 8 })
        }
        .width('100%')

        if (item.tea_name.length > 0) {
          Text('发布教师：' + item.tea_name)
            .fontSize(12)
            .fontColor(UiStyle.TEXT_HINT)
            .width('100%')
            .margin({ top: 8 })
        }
        Text(this.timeText(item))
          .fontSize(12)
          .fontColor(UiStyle.TEXT_HINT)
          .width('100%')
          .margin({ top: 6 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text('›').fontSize(20).fontColor(UiStyle.TEXT_HINT).margin({ left: 8 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(UiStyle.GLASS_CARD_STRONG)
    .borderRadius(UiStyle.RADIUS_CARD)
    .border({ width: 1, color: UiStyle.GLASS_BORDER })
    .shadow({ radius: 18, color: UiStyle.SHADOW_CARD, offsetY: 8 })
    .scale({
      x: this.pressedKey === item.id.toString() ? 0.975 : 1,
      y: this.pressedKey === item.id.toString() ? 0.975 : 1
    })
    .animation({ duration: 240, curve: curves.springMotion(0.3, 0.9) })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressedKey = item.id.toString();
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressedKey = '';
      }
    })
    .onClick(() => {
      const param = new DtApplyNavParam();
      param.id = item.apply_id > 0 ? item.apply_id : item.id;
      param.applyType = this.applyType;
      param.batchNo = item.batch_no;
      this.navStack.pushPathByName('signupDetail', param);
    })
  }

  @Builder
  footerHint() {
    Row() {
      if (this.loading) {
        LoadingProgress().width(20).height(20).color(UiStyle.PRIMARY)
        Text('加载中...').fontSize(13).fontColor(UiStyle.TEXT_HINT).margin({ left: 6 })
      } else if (this.pageNum >= this.pageCount) {
        Text('没有更多了').fontSize(13).fontColor(UiStyle.TEXT_HINT)
      } else {
        Text('加载更多...').fontSize(13).fontColor(UiStyle.TEXT_HINT)
      }
    }
    .width('100%')
    .height(48)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.loadMore();
    })
  }
}
