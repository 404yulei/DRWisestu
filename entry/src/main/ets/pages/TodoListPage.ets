import { DtTodoItem } from '../model/ModuleModels';
import { HomeService } from '../service/HomeService';
import { ErrHandler } from '../common/ErrHandler';
import { AppConfig } from '../common/AppConfig';
import { UiStyle } from '../common/UiStyle';
import { SystemBar } from '../common/SystemBar';
import { ToastUtil } from '../common/utils/ToastUtil';
import { EmptyView } from '../components/EmptyView';
import { LoadingView } from '../components/LoadingView';
import { AmbientBackdrop } from '../components/AmbientBackdrop';
import { uiMaterial, curves } from '@kit.ArkUI';
import { hdsMaterial, HdsNavDestination, ScrollEffectType, TextStyleMode } from '@kit.UIDesignKit';

@Component
export struct TodoListPage {
  private navStack: NavPathStack = new NavPathStack();
  private contentScroller: Scroller = new Scroller();
  @State items: DtTodoItem[] = [];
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
      const page = await HomeService.getUnreadList(1, 30);
      this.items = page.list;
      this.pageNum = 1;
      this.pageCount = page.pageCount;
      this.firstLoaded = true;
      AppStorage.setOrCreate('unreadCount', page.rowCount);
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
      const page = await HomeService.getUnreadList(next, 30);
      this.items = this.items.concat(page.list);
      this.pageNum = next;
      this.pageCount = page.pageCount;
    } catch (err) {
      ErrHandler.handle(err);
    }
    this.loading = false;
  }

  private timeText(item: DtTodoItem): string {
    if (item.days > 1) {
      return item.push_date;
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

  private menuColor(menuId: string): string {
    if (menuId === 'leave') {
      return '#EC407A';
    }
    if (menuId === 'notice') {
      return '#AB47BC';
    }
    if (menuId === 'apply') {
      return '#7E57C2';
    }
    if (menuId === 'signup') {
      return '#5C6BC0';
    }
    if (menuId === 'collect') {
      return '#00ACC1';
    }
    if (menuId === 'signin') {
      return '#009688';
    }
    if (menuId === 'process') {
      return '#7CB342';
    }
    if (menuId === 'process_gate') {
      return '#FB8C00';
    }
    if (menuId === 'sanitation') {
      return '#A1887F';
    }
    if (menuId === 'news') {
      return '#FF8A65';
    }
    if (menuId === 'repair_stu' || menuId === 'repair') {
      return '#F4511E';
    }
    return UiStyle.PRIMARY;
  }

  private confirmClear(): void {
    AlertDialog.show({
      title: '确认清除',
      message: '确认清除当前列表的全部未读消息？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      systemMaterial: new uiMaterial.ImmersiveMaterial(),
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '清除',
        fontColor: '#E53935',
        action: () => {
          this.doClear();
        }
      }
    });
  }

  private async doClear(): Promise<void> {
    if (AppConfig.READ_ONLY && !AppConfig.MOCK_ENABLED) {
      ToastUtil.error('只读联调模式：已禁止清除真实消息');
      return;
    }
    try {
      await HomeService.clearStatus();
      this.reload();
    } catch (err) {
      ErrHandler.handle(err);
    }
  }

  private async markRead(item: DtTodoItem): Promise<void> {
    if (AppConfig.READ_ONLY && !AppConfig.MOCK_ENABLED) {
      return;
    }
    try {
      await HomeService.updateStatus(item.id);
      const current: number = AppStorage.get<number>('unreadCount') ?? 0;
      AppStorage.setOrCreate('unreadCount', Math.max(0, current - 1));
    } catch (err) {
      // 标记已读失败不阻塞阅读
    }
  }

  private openMessage(item: DtTodoItem): void {
    this.markRead(item);
    AlertDialog.show({
      title: item.title.length > 0 ? item.title : '未读消息',
      message: item.message.length > 0 ? item.message : '暂无详细内容',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      systemMaterial: new uiMaterial.ImmersiveMaterial(),
      primaryButton: {
        value: '知道了',
        action: () => {
        }
      }
    });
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
              ForEach(this.items, (item: DtTodoItem, index: number) => {
                ListItem() {
                  this.messageCard(item)
                }
                .opacity(this.shown ? 1 : 0)
                .translate({ y: this.shown ? 0 : 20 })
                .animation({ duration: 360, delay: index * 45, curve: curves.springMotion(0.4, 0.85) })
              }, (item: DtTodoItem) => item.id.toString())
              if (this.loading && this.items.length === 0) {
                ListItem() {
                  LoadingView({ text: '正在加载未读消息...' })
                }
              }
              if (this.firstLoaded && this.items.length === 0 && !this.loading) {
                ListItem() {
                  EmptyView({ msg: '暂无未读消息', loading: false })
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
          mainTitle: '未读消息'
        },
        menu: {
          value: this.items.length > 0 ? [{
            content: {
              label: '清除',
              type: TextStyleMode.NORMAL,
              isEnabled: true,
              action: () => {
                this.confirmClear();
              }
            }
          }] : []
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
  messageCard(item: DtTodoItem) {
    Row() {
      Column() {
        Row() {
          Text(item.title.length > 0 ? item.title : '未读消息')
            .fontSize(15)
            .fontColor(UiStyle.TEXT_PRIMARY)
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.timeText(item))
            .fontSize(12)
            .fontColor(UiStyle.TEXT_HINT)
            .margin({ left: 8 })
        }
        .width('100%')

        Text(item.message.length > 0 ? item.message : '暂无详细内容')
          .fontSize(13)
          .fontColor('#555555')
          .lineHeight(19)
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 6 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(UiStyle.GLASS_CARD_STRONG)
    .borderRadius(UiStyle.RADIUS_CARD)
    .border({ width: { left: 5 }, color: { left: this.menuColor(item.menu_id) } })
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
      this.openMessage(item);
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
