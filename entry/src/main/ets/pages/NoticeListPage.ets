import { DtNoticeItem } from '../model/ModuleModels';
import { NoticeService } from '../service/NoticeService';
import { ErrHandler } from '../common/ErrHandler';
import { UiStyle } from '../common/UiStyle';
import { SystemBar } from '../common/SystemBar';
import { EmptyView } from '../components/EmptyView';
import { LoadingView } from '../components/LoadingView';
import { AmbientBackdrop } from '../components/AmbientBackdrop';
import { hdsMaterial, HdsNavDestination, ScrollEffectType } from '@kit.UIDesignKit';
import { curves } from '@kit.ArkUI';

@Component
export struct NoticeListPage {
  private navStack: NavPathStack = new NavPathStack();
  private contentScroller: Scroller = new Scroller();
  @State items: DtNoticeItem[] = [];
  @State pageNum: number = 1;
  @State pageCount: number = 1;
  @State loading: boolean = false;
  @State refreshing: boolean = false;
  @State firstLoaded: boolean = false;
  @State shown: boolean = false;
  @State pressedKey: string = '';
  @State refreshState: RefreshStatus = RefreshStatus.Inactive;
  @State pullOffset: number = 0;
  @StorageProp('safeTop') safeTop: number = 0;
  @StorageProp('safeBottom') safeBottom: number = 0;

  private async reload(): Promise<void> {
    this.loading = true;
    try {
      const page = await NoticeService.getList(1, 30);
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
      const page = await NoticeService.getList(next, 30);
      this.items = this.items.concat(page.list);
      this.pageNum = next;
      this.pageCount = page.pageCount;
    } catch (err) {
      ErrHandler.handle(err);
    }
    this.loading = false;
  }

  private timeText(item: DtNoticeItem): string {
    if (item.days > 1) {
      return item.published_date;
    }
    if (item.days === 1) {
      return '1天前';
    }
    if (item.hours > 0) {
      return item.hours.toString() + '小时前';
    }
    if (item.mins > 0) {
      return item.mins.toString() + '分钟前';
    }
    return '刚刚';
  }

  aboutToAppear(): void {
    SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
  }

  private refreshTopInset(): number {
    return this.safeTop + 56 + 16;
  }

  private refreshProgress(): number {
    if (this.refreshState === RefreshStatus.Refresh) {
      return 1;
    }
    if (this.refreshState === RefreshStatus.Drag || this.refreshState === RefreshStatus.OverDrag) {
      return Math.min(1, Math.max(0, this.pullOffset / 64));
    }
    return 0;
  }

  @Builder
  refreshPlaceholder() {
    Row()
      .width('100%')
      .constraintSize({ minHeight: 32 })
      .opacity(0)
  }

  @Builder
  refreshIndicator() {
    Column() {
      LoadingProgress()
        .width(24)
        .height(24)
        .color(UiStyle.PRIMARY)
        .opacity(this.refreshProgress())
        .scale({
          x: 0.4 + 0.6 * this.refreshProgress(),
          y: 0.4 + 0.6 * this.refreshProgress()
        })
        .animation({ duration: 160, curve: curves.springMotion(0.32, 0.86) })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .position({ x: 0, y: this.refreshTopInset() })
    .hitTestBehavior(HitTestMode.None)
  }

  build() {
    HdsNavDestination() {
      Stack({ alignContent: Alignment.TopStart }) {
        AmbientBackdrop()

        Column() {
          Refresh({ refreshing: $$this.refreshing, builder: this.refreshPlaceholder() }) {
            List({ space: 12, scroller: this.contentScroller }) {
              ListItem() {
                Column()
                  .width('100%')
                  .height(this.safeTop + 56)
              }
              ForEach(this.items, (item: DtNoticeItem, index: number) => {
                ListItem() {
                  this.noticeCard(item)
                }
                .opacity(this.shown ? 1 : 0)
                .translate({ y: this.shown ? 0 : 20 })
                .animation({ duration: 360, delay: index * 45, curve: curves.springMotion(0.4, 0.85) })
              }, (item: DtNoticeItem) => item.id.toString())
              if (this.loading && this.items.length === 0) {
                ListItem() {
                  LoadingView({ text: '正在加载通知...' })
                }
              }
              if (this.firstLoaded && this.items.length === 0 && !this.loading) {
                ListItem() {
                  EmptyView({ msg: '暂无通知', loading: false })
                }
              }
              if (this.items.length > 0) {
                ListItem() {
                  this.footerHint()
                }
              }
              ListItem() {
                Column()
                  .width('100%')
                  .height(this.safeBottom + 8)
              }
            }
            .width('100%')
            .height('100%')
            .padding({ left: 16, right: 16 })
            .onReachEnd(() => {
              this.loadMore();
            })
          }
          .onRefreshing(() => {
            this.reload();
          })
          .onStateChange((state: RefreshStatus) => {
            this.refreshState = state;
          })
          .onOffsetChange((offset: number) => {
            this.pullOffset = offset;
          })
          .layoutWeight(1)
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        }
        .width('100%')
        .height('100%')
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])

        this.refreshIndicator()
      }
      .width('100%')
      .height('100%')
    }
    .titleBar({
      content: {
        title: {
          mainTitle: '通知'
        }
      },
      style: {
        scrollEffectOpts: {
          enableScrollEffect: true,
          enableRefreshOffsetChange: false,
          scrollEffectType: ScrollEffectType.GRADIENT_BLUR
        },
        originalStyle: {
          backgroundStyle: {
            backgroundColor: '#CCF3F8FF',
            blurRadius: 8
          }
        },
        scrollEffectStyle: {
          backgroundStyle: {
            maskExtraHeight: 16,
            blurRadius: 24
          }
        },
        systemMaterialEffect: {
          materialType: hdsMaterial.MaterialType.ADAPTIVE,
          materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
        }
      },
      avoidLayoutSafeArea: true,
      enableComponentSafeArea: false
    })
    .bindToScrollable([this.contentScroller])
    .ignoreLayoutSafeArea([LayoutSafeAreaType.SYSTEM], [LayoutSafeAreaEdge.TOP, LayoutSafeAreaEdge.BOTTOM])
    .backgroundColor(UiStyle.PAGE_BOTTOM)
    .onReady((ctx: NavDestinationContext) => {
      this.navStack = ctx.pathStack;
    })
    .onShown(() => {
      this.reload();
    })
  }

  @Builder
  noticeCard(item: DtNoticeItem) {
    Row() {
      Column() {
        if (item.notice_priority_name.length > 0) {
          Text(item.notice_priority_name)
            .fontSize(11)
            .fontColor('#FFFFFF')
            .backgroundColor(UiStyle.PRIMARY)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .borderRadius(6)
        }
        Text(item.title)
          .fontSize(15)
          .fontColor(UiStyle.TEXT_PRIMARY)
          .margin({ top: 8 })
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.timeText(item))
          .fontSize(12)
          .fontColor(UiStyle.TEXT_HINT)
          .margin({ top: 8 })
          .width('100%')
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
      this.navStack.pushPathByName('noticeDetail', item.notice_id > 0 ? item.notice_id : item.id);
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
