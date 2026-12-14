import { DtLeaveRecord } from '../model/LeaveModels';
import { LeaveService } from '../service/LeaveService';
import { SessionStore } from '../common/SessionStore';
import { ErrHandler } from '../common/ErrHandler';
import { UiStyle } from '../common/UiStyle';
import { SystemBar } from '../common/SystemBar';
import { EmptyView } from '../components/EmptyView';
import { LoadingView } from '../components/LoadingView';
import { AmbientBackdrop } from '../components/AmbientBackdrop';
import { curves } from '@kit.ArkUI';
import { hdsMaterial, HdsNavDestination, ScrollEffectType } from '@kit.UIDesignKit';
import { motion } from '@kit.MultimodalAwarenessKit';

@Component
export struct LeaveIndexPage {
  private navStack: NavPathStack = new NavPathStack();
  private contentScroller: Scroller = new Scroller();
  @State records: DtLeaveRecord[] = [];
  @State pageNum: number = 1;
  @State pageCount: number = 1;
  @State loading: boolean = false;
  @State refreshing: boolean = false;
  @State firstLoaded: boolean = false;
  @State shown: boolean = false;
  @State pressedKey: string = '';
  @State refreshState: RefreshStatus = RefreshStatus.Inactive;
  @State pullOffset: number = 0;
  @State fabOnRight: boolean = true;
  @State fabHasAppeared: boolean = false;
  @StorageProp('safeTop') safeTop: number = 0;
  @StorageProp('safeBottom') safeBottom: number = 0;

  private loginName(): string {
    return SessionStore.userInfo === null ? '' : SessionStore.userInfo.login_name;
  }

  private async reload(): Promise<void> {
    this.loading = true;
    try {
      const page = await LeaveService.getLeaveList(this.loginName(), 1, 30);
      this.records = page.list;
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
    if (this.loading) {
      return;
    }
    if (this.pageNum >= this.pageCount) {
      return;
    }
    this.loading = true;
    const next: number = this.pageNum + 1;
    try {
      const page = await LeaveService.getLeaveList(this.loginName(), next, 30);
      this.records = this.records.concat(page.list);
      this.pageNum = next;
      this.pageCount = page.pageCount;
    } catch (err) {
      ErrHandler.handle(err);
    }
    this.loading = false;
  }

  private reviewColor(name: string): string {
    if (name === '驳回') {
      return '#FF0000';
    }
    if (name === '审批中') {
      return '#20B2AA';
    }
    return '#32CD32';
  }

  private recordTimeText(item: DtLeaveRecord): string {
    if (item.leave_time && item.leave_time.length > 0) {
      return item.leave_time;
    }
    const shortTime: string = item.short_time ? item.short_time : '';
    const timeInfo: string = item.time_info ? item.time_info : '';
    return shortTime + '(' + timeInfo + ')';
  }

  private handleHoldingHandChange: Callback<motion.HoldingHandStatus> = (status: motion.HoldingHandStatus) => {
    if (!canIUse('SystemCapability.MultimodalAwareness.Motion')) {
      return;
    }
    if (status === motion.HoldingHandStatus.LEFT_HAND_HELD) {
      this.fabOnRight = false;
    } else if (status === motion.HoldingHandStatus.RIGHT_HAND_HELD) {
      this.fabOnRight = true;
    }
  };

  aboutToAppear(): void {
    SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
    try {
      if (canIUse('SystemCapability.MultimodalAwareness.Motion')) {
        motion.on('holdingHandChanged', this.handleHoldingHandChange);
      }
    } catch (error) {
      // 设备不支持智感握姿时保持默认位置
    }
  }

  aboutToDisappear(): void {
    try {
      if (canIUse('SystemCapability.MultimodalAwareness.Motion')) {
        motion.off('holdingHandChanged', this.handleHoldingHandChange);
      }
    } catch (error) {
      // 已取消订阅或设备不支持时忽略
    }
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

  private fabBottom(): number {
    return Math.max(36, this.safeBottom + 16);
  }

  private fabRules(onRight: boolean): AlignRuleOption {
    if (onRight) {
      return {
        right: { anchor: '__container__', align: HorizontalAlign.End },
        bottom: { anchor: '__container__', align: VerticalAlign.Bottom }
      };
    }
    return {
      left: { anchor: '__container__', align: HorizontalAlign.Start },
      bottom: { anchor: '__container__', align: VerticalAlign.Bottom }
    };
  }

  @Builder
  fabButton(onRight: boolean) {
    Button('+', { type: ButtonType.Normal })
      .width(58)
      .height(58)
      .borderRadius(29)
      .fontSize(30)
      .fontColor(Color.White)
      .linearGradient({
        angle: 135,
        colors: [['#4FC3F7', 0.0], ['#1976D2', 0.55], ['#1565C0', 1.0]]
      })
      .shadow({ radius: 24, color: UiStyle.GLOW_PRIMARY, offsetY: 10 })
      .alignRules(this.fabRules(onRight))
      .margin({ left: 22, right: 22, bottom: this.fabBottom() })
      .transition(TransitionEffect.move(onRight ? TransitionEdge.END : TransitionEdge.START)
        .animation({
          curve: this.fabHasAppeared ? curves.interpolatingSpring(0, 1, 170, 17) :
            curves.interpolatingSpring(0, 1, 200, 17)
        }))
      .onAppear(() => {
        this.fabHasAppeared = true;
      })
      .scale({ x: this.pressedKey === 'fab' ? 0.92 : 1, y: this.pressedKey === 'fab' ? 0.92 : 1 })
      .animation({ duration: 260, curve: curves.springMotion(0.3, 0.9) })
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          this.pressedKey = 'fab';
        } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
          this.pressedKey = '';
        }
      })
      .onClick(() => {
        this.navStack.pushPathByName('leaveNew', '');
      })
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
              ForEach(this.records, (item: DtLeaveRecord, index: number) => {
                ListItem() {
                  this.leaveCard(item)
                }
                .opacity(this.shown ? 1 : 0)
                .translate({ y: this.shown ? 0 : 20 })
                .animation({ duration: 360, delay: index * 45, curve: curves.springMotion(0.4, 0.85) })
              }, (item: DtLeaveRecord) => item.id.toString() + '_' + item.review_name + '_' + item.report_status_name)
              if (this.loading && this.records.length === 0) {
                ListItem() {
                  LoadingView({ text: '正在加载请假记录...' })
                }
              }
              if (this.firstLoaded && this.records.length === 0 && !this.loading) {
                ListItem() {
                  EmptyView({ msg: '暂无请假', loading: false })
                }
              }
              if (this.records.length > 0) {
                ListItem() {
                  this.footerHint()
                }
              }
              ListItem() {
                Column()
                  .width('100%')
                  .height(this.safeBottom + 100)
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

        RelativeContainer() {
          if (this.fabOnRight) {
            this.fabButton(true)
          } else {
            this.fabButton(false)
          }
        }
        .width('100%')
        .height('100%')
        .hitTestBehavior(HitTestMode.Transparent)
      }
      .width('100%')
      .height('100%')
    }
    .titleBar({
      content: {
        title: {
          mainTitle: '请假'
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
  leaveCard(item: DtLeaveRecord) {
    Row() {
      Column() {
        Flex({ wrap: FlexWrap.Wrap }) {
          Text(item.leave_type_name)
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor(UiStyle.PRIMARY)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .borderRadius(6)
            .margin({ right: 8, top: 2 })
          if (item.walk_out === 1) {
            Text('需要离校').fontSize(11).fontColor(UiStyle.TEXT_SECONDARY).margin({ right: 8, top: 4 })
          }
          if (item.city_out === 1) {
            Text('需要离市').fontSize(11).fontColor(UiStyle.TEXT_SECONDARY).margin({ right: 8, top: 4 })
          }
          if (item.province_out === 1) {
            Text('需要离省').fontSize(11).fontColor(UiStyle.TEXT_SECONDARY).margin({ right: 8, top: 4 })
          }
          if (item.need_report === 1) {
            Text(item.report_status_name).fontSize(11).fontColor(UiStyle.TEXT_SECONDARY).margin({ right: 8, top: 4 })
          }
        }
        .width('100%')

        Text(this.recordTimeText(item))
          .fontSize(14)
          .fontColor('#333333')
          .margin({ top: 8 })
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text('›').fontSize(20).fontColor(UiStyle.TEXT_HINT).margin({ left: 8 })
    }
    .width('100%')
    .padding(14)
    .backgroundColor(UiStyle.GLASS_CARD_STRONG)
    .borderRadius(UiStyle.RADIUS_CARD)
    .border({ width: { left: 5 }, color: { left: this.reviewColor(item.review_name) } })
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
      this.navStack.pushPathByName('leaveDetail', item.id);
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
