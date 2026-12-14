import { common } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { SessionStore } from '../common/SessionStore';
import { NavHolder } from '../common/NavHolder';
import { UiStyle } from '../common/UiStyle';
import { AmbientBackdrop } from '../components/AmbientBackdrop';
import { LoginPage } from './LoginPage';
import { HomePage } from './HomePage';
import { LeaveIndexPage } from './LeaveIndexPage';
import { LeaveNewPage } from './LeaveNewPage';
import { LeaveDetailPage } from './LeaveDetailPage';
import { NoticeListPage } from './NoticeListPage';
import { NoticeDetailPage } from './NoticeDetailPage';
import { TodoListPage } from './TodoListPage';
import { SignupListPage } from './SignupListPage';
import { SignupDetailPage } from './SignupDetailPage';
import { MyInfoPage } from './MyInfoPage';
import { AccountPage } from './AccountPage';
import { HdsNavigation } from '@kit.UIDesignKit';

@Entry
@Component
struct Index {
  @StorageLink('isLogged') isLogged: boolean = false;
  @State isReady: boolean = false;
  private pageStack: NavPathStack = new NavPathStack();

  @Builder
  pageMap(name: string) {
    if (name === 'leaveIndex') {
      LeaveIndexPage()
    } else if (name === 'leaveNew') {
      LeaveNewPage()
    } else if (name === 'leaveDetail') {
      LeaveDetailPage()
    } else if (name === 'noticeList') {
      NoticeListPage()
    } else if (name === 'noticeDetail') {
      NoticeDetailPage()
    } else if (name === 'todoList') {
      TodoListPage()
    } else if (name === 'signupList') {
      SignupListPage()
    } else if (name === 'signupDetail') {
      SignupDetailPage()
    } else if (name === 'myInfo') {
      MyInfoPage()
    } else if (name === 'account') {
      AccountPage()
    }
  }

  async aboutToAppear(): Promise<void> {
    NavHolder.setStack(this.pageStack);
    this.loadSafeInsets();
    const context = getContext(this) as common.UIAbilityContext;
    await SessionStore.ensureReady(context);
    const name: string = SessionStore.userInfo === null ? '' : SessionStore.userInfo.name;
    AppStorage.setOrCreate('userName', name);
    this.isLogged = SessionStore.isLoggedIn();
    this.isReady = true;
  }

  private loadSafeInsets(): void {
    const ctx = this.getUIContext().getHostContext();
    if (ctx === undefined) {
      return;
    }
    window.getLastWindow(ctx).then((win: window.Window) => {
      const systemArea: window.AvoidArea = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
      const indicatorArea: window.AvoidArea = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
      AppStorage.setOrCreate('safeTop', px2vp(systemArea.topRect.height));
      AppStorage.setOrCreate('safeBottom',
        px2vp(Math.max(systemArea.bottomRect.height, indicatorArea.bottomRect.height)));
    }).catch(() => {
    });
  }

  build() {
    Column() {
      HdsNavigation(this.pageStack) {
        if (!this.isReady) {
          Stack({ alignContent: Alignment.Center }) {
            AmbientBackdrop()
            LoadingProgress().width(44).height(44).color(UiStyle.PRIMARY)
          }
          .width('100%')
          .height('100%')
          .backgroundColor(UiStyle.PAGE_BOTTOM)
        } else if (this.isLogged) {
          HomePage()
        } else {
          LoginPage()
        }
      }
      .navDestination(this.pageMap)
      .mode(NavigationMode.Stack)
      .hideTitleBar(true)
      .backgroundColor(UiStyle.PAGE_BOTTOM)
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
