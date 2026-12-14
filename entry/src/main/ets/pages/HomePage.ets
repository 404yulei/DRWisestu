import { DtMenuColor, DtMenuItem } from '../model/UserModels';
import { SessionStore } from '../common/SessionStore';
import { NavHolder } from '../common/NavHolder';
import { AuthService } from '../service/AuthService';
import { HomeService } from '../service/HomeService';
import { AppConfig } from '../common/AppConfig';
import { UiStyle } from '../common/UiStyle';
import { SystemBar } from '../common/SystemBar';
import { ToastUtil } from '../common/utils/ToastUtil';
import { uiMaterial, curves } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { EmptyView } from '../components/EmptyView';
import { AmbientBackdrop } from '../components/AmbientBackdrop';

@Component
export struct HomePage {
  @StorageLink('userName') userName: string = '';
  @State menus: DtMenuItem[] = [];
  @State drawerOpen: boolean = false;
  @State cardsIn: boolean = false;
  @State pressedId: string = '';
  @State panelVisibility: Visibility = Visibility.Hidden;
  @StorageLink('unreadCount') unreadCount: number = 0;
  @StorageProp('safeTop') safeTop: number = 0;
  @StorageProp('safeBottom') safeBottom: number = 0;

  aboutToAppear(): void {
    SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
    const all: DtMenuItem[] = SessionStore.menus;
    const result: DtMenuItem[] = [];
    for (let i = 0; i < all.length; i++) {
      if (all[i].domain === 'S' && all[i].view_permit) {
        result.push(all[i]);
      }
    }
    this.menus = result;
    if (this.userName.length === 0 && SessionStore.userInfo !== null) {
      this.userName = SessionStore.userInfo.name;
    }
    let iconLog: string = '';
    for (let i = 0; i < result.length; i++) {
      iconLog += result[i].id + ':' + result[i].icon + ';';
    }
    hilog.info(0x0001, 'WiseStuApi', 'menuIcons=%{public}s', iconLog);
    this.refreshUnread();
  }

  private async refreshUnread(): Promise<void> {
    try {
      const page = await HomeService.getUnreadList(1, 1);
      this.unreadCount = page.rowCount;
    } catch (err) {
      this.unreadCount = 0;
    }
  }

  private simpleGridRows(): number {
    if (this.menus.length === 0) {
      return 1;
    }
    return Math.ceil(this.menus.length / 2);
  }

  private simpleRows(): number[] {
    const rows: number[] = [];
    const count: number = this.simpleGridRows();
    for (let i = 0; i < count; i++) {
      rows.push(i);
    }
    return rows;
  }

  private menuColor(menu: DtMenuItem): string {
    const color: DtMenuColor = menu.color;
    if (color && color.backgroundValue && color.backgroundValue.length > 0) {
      return '#' + color.backgroundValue;
    }
    return '#1976D2';
  }

  private displayName(): string {
    return this.userName.length > 0 ? this.userName : '同学';
  }

  private hexPart(value: number): string {
    const text: string = Math.max(0, Math.min(255, Math.round(value))).toString(16);
    return text.length === 1 ? '0' + text : text;
  }

  private shade(hex: string, ratio: number): string {
    if (hex.length !== 7) {
      return hex;
    }
    const r: number = parseInt(hex.substring(1, 3), 16);
    const g: number = parseInt(hex.substring(3, 5), 16);
    const b: number = parseInt(hex.substring(5, 7), 16);
    if (ratio >= 0) {
      return '#' + this.hexPart(r + (255 - r) * ratio) + this.hexPart(g + (255 - g) * ratio) +
        this.hexPart(b + (255 - b) * ratio);
    }
    const keep: number = 1 + ratio;
    return '#' + this.hexPart(r * keep) + this.hexPart(g * keep) + this.hexPart(b * keep);
  }

  private tileGradient(menu: DtMenuItem): Array<[ResourceColor, number]> {
    const base: string = this.cardColor(menu);
    const light: string = this.shade(base, 0.26);
    const deep: string = this.shade(base, -0.16);
    return [[light, 0.0], [base, 0.52], [deep, 1.0]];
  }

  private menuGlow(menu: DtMenuItem): string {
    const color: DtMenuColor = menu.color;
    if (color && color.backgroundValue && color.backgroundValue.length >= 6) {
      return '#66' + color.backgroundValue.substring(0, 6);
    }
    return UiStyle.GLOW_BLUE;
  }

  private menuTileColor(menu: DtMenuItem): string {
    const color: DtMenuColor = menu.color;
    if (color && color.backgroundValue && color.backgroundValue.length >= 6) {
      return '#1A' + color.backgroundValue.substring(0, 6);
    }
    return '#1A1976D2';
  }

  private sliceMenus(start: number, end: number): DtMenuItem[] {
    const result: DtMenuItem[] = [];
    for (let i = start; i < end && i < this.menus.length; i++) {
      result.push(this.menus[i]);
    }
    return result;
  }

  private hasIcon(id: string): boolean {
    return ['leave', 'notice', 'apply', 'signup', 'collect', 'signin', 'process', 'process_gate', 'sanitation',
      'news', 'repair_stu', 'repair'].indexOf(id) >= 0;
  }

  private iconRes(id: string): Resource {
    if (id === 'leave') {
      return $rawfile('icons/leave.svg');
    }
    if (id === 'apply') {
      return $rawfile('icons/apply.svg');
    }
    if (id === 'signup') {
      return $rawfile('icons/signup.svg');
    }
    if (id === 'collect') {
      return $rawfile('icons/collect.svg');
    }
    if (id === 'signin') {
      return $rawfile('icons/signin.svg');
    }
    if (id === 'process') {
      return $rawfile('icons/process.svg');
    }
    if (id === 'process_gate') {
      return $rawfile('icons/process_gate.svg');
    }
    if (id === 'sanitation') {
      return $rawfile('icons/sanitation.svg');
    }
    if (id === 'news') {
      return $rawfile('icons/news.svg');
    }
    if (id === 'repair_stu' || id === 'repair') {
      return $rawfile('icons/repair.svg');
    }
    return $rawfile('icons/notice.svg');
  }

  private cardColor(menu: DtMenuItem): string {
    const id: string = menu.id;
    if (id === 'leave') {
      return '#EC407A';
    }
    if (id === 'notice') {
      return '#AB47BC';
    }
    if (id === 'apply') {
      return '#7E57C2';
    }
    if (id === 'signup') {
      return '#5C6BC0';
    }
    if (id === 'collect') {
      return '#00ACC1';
    }
    if (id === 'signin') {
      return '#009688';
    }
    if (id === 'process') {
      return '#7CB342';
    }
    if (id === 'process_gate') {
      return '#FB8C00';
    }
    if (id === 'sanitation') {
      return '#A1887F';
    }
    if (id === 'news') {
      return '#FF8A65';
    }
    if (id === 'repair_stu' || id === 'repair') {
      return '#F4511E';
    }
    return this.menuColor(menu);
  }

  private cardGlow(menu: DtMenuItem): string {
    const color: string = this.cardColor(menu);
    if (color.length === 7) {
      return '#3D' + color.substring(1);
    }
    return '#26000000';
  }

  private onMenuClick(menu: DtMenuItem): void {
    if (menu.id === 'leave') {
      NavHolder.push('leaveIndex', '');
    } else if (menu.id === 'notice') {
      NavHolder.push('noticeList', '');
    } else if (menu.id === 'signup') {
      NavHolder.push('signupList', '');
    } else {
      ToastUtil.info('功能开发中');
    }
  }

  private openDrawer(): void {
    this.panelVisibility = Visibility.Visible;
    this.drawerOpen = true;
  }

  private closeDrawer(): void {
    this.panelVisibility = Visibility.Hidden;
    setTimeout(() => {
      this.drawerOpen = false;
    }, 300);
  }

  private confirmLogout(): void {    AlertDialog.show({
      title: '确认',
      message: '是否退出当前帐号？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      systemMaterial: new uiMaterial.ImmersiveMaterial(),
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

  private async doLogout(): Promise<void> {
    await AuthService.logout();
    SessionStore.clear();
    NavHolder.clearAll();
    AppStorage.setOrCreate('isLogged', false);
    AppStorage.setOrCreate('userName', '');
  }

  build() {
    SideBarContainer(SideBarContainerType.Overlay) {
      this.sideBarPanel()

      Stack({ alignContent: Alignment.TopStart }) {
        AmbientBackdrop({ tone: 2 })

        Scroll() {
          Column() {
            Column()
              .width('100%')
              .height(this.safeTop + 56)
            if (this.menus.length === 0) {
              EmptyView({ msg: '暂无可用功能', loading: false })
            } else if (this.menus.length < 4) {
              this.simpleGrid()
            } else {
              this.bentoTiles()
              if (this.menus.length > 4) {
                this.middleRow()
              }
              if (this.menus.length > 8) {
                this.tailRow()
              }
            }
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)
          .padding({ left: 12, right: 12, bottom: this.safeBottom + 24 })
          .onAppear(() => {
            this.cardsIn = true;
          })
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Off)
        .align(Alignment.Top)

        this.topBar()

        if (this.drawerOpen) {
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('#66000000')
            .visibility(this.panelVisibility)
            .transition(TransitionEffect.OPACITY.animation({ duration: 240 }))
            .onClick(() => {
              this.closeDrawer();
            })
        }
      }
      .width('100%')
      .height('100%')
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      .backgroundColor(UiStyle.PAGE_BOTTOM)
    }
    .showSideBar(this.drawerOpen)
    .showControlButton(false)
    .sideBarWidth(272)
    .minSideBarWidth(200)
    .maxSideBarWidth(300)
    .autoHide(false)
    .sideBarPosition(SideBarPosition.Start)
    .divider({ strokeWidth: 0 })
    .onChange((value: boolean) => {
      this.drawerOpen = value;
    })
    .width('100%')
    .height('100%')
    .backgroundColor(UiStyle.PAGE_BOTTOM)
  }

  @Builder
  topBar() {
    Column() {
      Row() {
        this.hamburger()
        Text(AppConfig.APP_TITLE)
          .fontSize(20)
          .fontColor(UiStyle.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 8 })
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        this.mailButton()
      }
      .width('100%')
      .height(56)
      .padding({ left: 12, right: 12 })
    }
    .width('100%')
    .padding({ top: this.safeTop })
    .backgroundColor('#CCF3F8FF')
    .systemMaterial(new uiMaterial.ImmersiveMaterial({
      style: uiMaterial.ImmersiveStyle.REGULAR,
      interactive: true,
      lightEffect: { color: undefined }
    }))
    .border({ width: { bottom: 1 }, color: { bottom: UiStyle.HAIRLINE } })
  }

  @Builder
  simpleGrid() {
    Column({ space: 12 }) {
      ForEach(this.simpleRows(), (rowIndex: number) => {
        Row({ space: 12 }) {
          ForEach(this.sliceMenus(rowIndex * 2, rowIndex * 2 + 2), (item: DtMenuItem, idx: number) => {
            Column() {
              this.tile(item, false, rowIndex * 2 + idx)
            }
            .layoutWeight(1)
            .height(96)
          }, (item: DtMenuItem) => item.id)
          if (this.sliceMenus(rowIndex * 2, rowIndex * 2 + 2).length === 1) {
            Column()
              .layoutWeight(1)
              .height(96)
          }
        }
        .width('100%')
      }, (rowIndex: number) => rowIndex.toString())
    }
    .width('100%')
    .margin({ top: 6 })
  }

  @Builder
  mailButton() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column() {
        Image($rawfile('icons/notice.svg'))
          .width(22)
          .height(22)
          .fillColor(UiStyle.TEXT_PRIMARY)
          .objectFit(ImageFit.Contain)
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .borderRadius(20)
      .backgroundColor('#EAF1FB')
      .border({ width: 1, color: UiStyle.GLASS_BORDER })

      if (this.unreadCount > 0) {
        Text(this.unreadCount > 99 ? '99+' : this.unreadCount.toString())
          .fontSize(10)
          .fontColor(Color.White)
          .height(18)
          .constraintSize({ minWidth: 18 })
          .padding({ left: 5, right: 5 })
          .textAlign(TextAlign.Center)
          .backgroundColor('#E53935')
          .borderRadius(9)
          .border({ width: 1.5, color: UiStyle.GLASS_RIM })
          .offset({ x: 4, y: -4 })
      }
    }
    .width(40)
    .height(40)
    .onClick(() => {
      NavHolder.push('todoList', '');
    })
  }

  @Builder
  hamburger() {
    Column() {
      Column().width(20).height(2).borderRadius(1).backgroundColor(UiStyle.TEXT_PRIMARY)
      Column().width(20).height(2).borderRadius(1).backgroundColor(UiStyle.TEXT_PRIMARY).margin({ top: 4 })
      Column().width(20).height(2).borderRadius(1).backgroundColor(UiStyle.TEXT_PRIMARY).margin({ top: 4 })
    }
    .width(40)
    .height(40)
    .justifyContent(FlexAlign.Center)
    .borderRadius(20)
    .backgroundColor('#EAF1FB')
    .border({ width: 1, color: UiStyle.GLASS_BORDER })
    .onClick(() => {
      this.openDrawer();
    })
  }

  @Builder
  bentoTiles() {
    Row({ space: 10 }) {
      Column() {
        this.tile(this.menus[0], true, 0)
      }
      .layoutWeight(1)
      .height('100%')

      Column({ space: 10 }) {
        Column() {
          this.tile(this.menus[1], false, 1)
        }
        .layoutWeight(1)
        .width('100%')

        Row({ space: 10 }) {
          Column() {
            this.tile(this.menus[2], false, 2)
          }
          .layoutWeight(1)
          .height('100%')

          if (this.menus.length >= 4) {
            Column() {
              this.tile(this.menus[3], false, 3)
            }
            .layoutWeight(1)
            .height('100%')
          }
        }
        .width('100%')
        .layoutWeight(1)
      }
      .layoutWeight(1)
      .height('100%')
    }
    .width('100%')
    .height(182)
    .margin({ top: 6 })
  }

  @Builder
  middleRow() {
    Row({ space: 10 }) {
      ForEach(this.sliceMenus(4, 8), (item: DtMenuItem, idx: number) => {
        Column() {
          this.tile(item, false, idx + 4)
        }
        .layoutWeight(1)
        .height('100%')
      }, (item: DtMenuItem) => item.id)
    }
    .width('100%')
    .height(88)
    .margin({ top: 10 })
  }

  @Builder
  tailRow() {
    Row({ space: 10 }) {
      ForEach(this.sliceMenus(8, this.menus.length), (item: DtMenuItem, idx: number) => {
        Column() {
          this.tile(item, false, idx + 8)
        }
        .layoutWeight(1)
        .height('100%')
      }, (item: DtMenuItem) => item.id)
    }
    .width('100%')
    .height(88)
    .margin({ top: 10 })
  }

  @Builder
  tile(menu: DtMenuItem, big: boolean, index: number) {
    Column() {
      Text(menu.title)
        .fontSize(big ? 18 : 14)
        .fontColor(Color.White)
        .fontWeight(FontWeight.Medium)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .textShadow({ radius: 6, color: '#33000000', offsetY: 1 })
      Blank()
      Row() {
        Blank()
        if (this.hasIcon(menu.id)) {
          Image(this.iconRes(menu.id))
            .width(big ? 46 : 30)
            .height(big ? 46 : 30)
            .fillColor('#F2FFFFFF')
            .objectFit(ImageFit.Contain)
        }
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding(big ? 14 : 10)
    .alignItems(HorizontalAlign.Start)
    .linearGradient({ angle: 145, colors: this.tileGradient(menu) })
    .borderRadius(18)
    .border({ width: 1, color: '#33FFFFFF' })
    .shadow({ radius: 16, color: this.cardGlow(menu), offsetY: 6 })
    .scale({
      x: this.pressedId === menu.id ? 0.96 : 1,
      y: this.pressedId === menu.id ? 0.96 : 1
    })
    .opacity(this.cardsIn ? 1 : 0)
    .translate({ y: this.cardsIn ? 0 : 22 })
    .animation({ duration: 420, delay: index * 55, curve: curves.springMotion(0.38, 0.82) })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressedId = menu.id;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressedId = '';
      }
    })
    .onClick(() => {
      this.onMenuClick(menu);
    })
  }

  @Builder
  sideBarPanel() {
    Column() {
      Column() {
        Text('您好，' + this.displayName() + '同学')
          .fontSize(18)
          .fontColor('#1A1A1A')
          .fontWeight(FontWeight.Bold)
        Text(SessionStore.collegeName)
          .fontSize(13)
          .fontColor(UiStyle.TEXT_HINT)
          .margin({ top: 6 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 20, right: 20, top: this.safeTop + 28, bottom: 20 })

      Divider().color('#1F000000')

      this.drawerItem('我的信息')
      this.drawerItem('账号安全')
      this.drawerItem('我的二维码')
      this.drawerItem('入校通行卡')
      this.drawerItem('离校通行卡')

      Blank()

      Row() {
        Text('退出当前帐号').fontSize(15).fontColor('#E53935')
      }
      .width('100%')
      .height(52)
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: this.safeBottom + 20 })
      .onClick(() => {
        this.panelVisibility = Visibility.Hidden;
        this.drawerOpen = false;
        this.confirmLogout();
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(UiStyle.GLASS_CARD_STRONG)
    .backgroundBlurStyle(BlurStyle.Thick)
    .border({ width: { right: 1 }, color: { right: UiStyle.GLASS_RIM } })
    .borderRadius({ topRight: 28, bottomRight: 28 })
    .clip(true)
    .visibility(this.panelVisibility)
    .transition(TransitionEffect.translate({ x: -48 })
      .combine(TransitionEffect.OPACITY)
      .animation({ duration: 280, curve: curves.springMotion(0.36, 0.86) }))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

  @Builder
  drawerItem(label: string) {
    Row() {
      Text(label).fontSize(15).fontColor(UiStyle.TEXT_PRIMARY)
      Blank()
      Text('›').fontSize(18).fontColor('#B9C2CF')
    }
    .width('100%')
    .height(52)
    .padding({ left: 20, right: 20 })
    .stateStyles({
      pressed: {
        .backgroundColor('#14000000')
      },
      normal: {
        .backgroundColor('#00000000')
      }
    })
    .onClick(() => {
      this.panelVisibility = Visibility.Hidden;
      this.drawerOpen = false;
      if (label === '我的信息') {
        NavHolder.push('myInfo', '');
      } else if (label === '账号安全' || label === '我的二维码') {
        NavHolder.push('account', '');
      } else {
        ToastUtil.info('功能开发中');
      }
    })
  }
}
