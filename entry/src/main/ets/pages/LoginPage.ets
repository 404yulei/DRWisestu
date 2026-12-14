import { AuthService } from '../service/AuthService';
import { SessionStore } from '../common/SessionStore';
import { ApiBusinessError } from '../model/ApiResponse';
import { ErrHandler } from '../common/ErrHandler';
import { ToastUtil } from '../common/utils/ToastUtil';
import { AppConfig } from '../common/AppConfig';
import { UiStyle } from '../common/UiStyle';
import { SystemBar } from '../common/SystemBar';
import { curves } from '@kit.ArkUI';

@Component
export struct LoginPage {
  @State schoolCode: string = '';
  @State schoolName: string = '';
  @State captchaEnabled: boolean = false;
  @State captchaImage: string = '';
  @State verificationId: string = '';
  @State verificationAnswer: string = '';
  @State loginName: string = '';
  @State password: string = '';
  @State showPassword: boolean = false;
  @State loading: boolean = false;
  @State resolving: boolean = false;
  @State shown: boolean = false;
  @State btnPressed: boolean = false;
  @StorageProp('safeTop') safeTop: number = 0;
  @StorageProp('safeBottom') safeBottom: number = 0;
  private lastResolvedCode: string = '';

  aboutToAppear(): void {
    this.applyLightStatusBar();
    if (SessionStore.collegeId.length === 5 && SessionStore.server.length > 0) {
      this.schoolCode = SessionStore.collegeId;
      this.schoolName = SessionStore.collegeName;
      this.captchaEnabled = SessionStore.captcha;
      this.lastResolvedCode = SessionStore.collegeId;
      if (this.captchaEnabled) {
        this.refreshCaptcha();
      }
    }
    if (SessionStore.loginNameList.length > 0) {
      this.loginName = SessionStore.loginNameList[SessionStore.loginNameList.length - 1];
    }
  }

  private applyLightStatusBar(): void {
    SystemBar.setContentColor(this.getUIContext().getHostContext(), true);
  }

  private async onSchoolCodeChange(value: string): Promise<void> {
    this.schoolCode = value;
    if (value.length < 5) {
      if (this.lastResolvedCode.length > 0) {
        this.clearSchool();
      }
    } else if (value.length === 5 && value !== this.lastResolvedCode) {
      await this.resolveSchool(value);
    }
  }

  private async resolveSchool(code: string): Promise<void> {
    if (this.resolving) {
      return;
    }
    this.resolving = true;
    try {
      const info = await AuthService.queryServer(code);
      if (info.server.length === 0) {
        this.schoolName = '';
        this.captchaEnabled = false;
        this.captchaImage = '';
        this.lastResolvedCode = '';
        SessionStore.resetCollege();
        ToastUtil.error('学校代码错误');
      } else {
        SessionStore.setCollege(info.id.length > 0 ? info.id : code, info.name, info.server, info.captcha);
        this.schoolName = info.name;
        this.captchaEnabled = info.captcha;
        this.lastResolvedCode = code;
        if (info.captcha) {
          await this.refreshCaptcha();
        } else {
          this.captchaImage = '';
          this.verificationId = '';
        }
      }
    } catch (err) {
      this.schoolName = '';
      this.captchaEnabled = false;
      this.lastResolvedCode = '';
      ErrHandler.handle(err);
    }
    this.resolving = false;
  }

  private async refreshCaptcha(): Promise<void> {
    try {
      const question = await AuthService.queryVerificationQuestion();
      this.verificationId = question.verification_id;
      this.captchaImage = question.verification_image;
    } catch (err) {
      // 验证码刷新失败不阻塞
    }
  }

  private clearSchool(): void {
    this.schoolCode = '';
    this.schoolName = '';
    this.captchaEnabled = false;
    this.captchaImage = '';
    this.verificationId = '';
    this.lastResolvedCode = '';
    SessionStore.resetCollege();
  }

  private async onSubmit(): Promise<void> {
    if (this.schoolName.length === 0) {
      ToastUtil.error('请输入学校代码');
      return;
    }
    if (this.loginName.length === 0) {
      ToastUtil.error('请输入学号/教工号/员工号');
      return;
    }
    if (this.password.length === 0) {
      ToastUtil.error('请输入密码');
      return;
    }
    if (this.captchaEnabled && this.verificationAnswer.length === 0) {
      ToastUtil.error('请输入验证码');
      return;
    }
    if (this.loading) {
      return;
    }
    this.loading = true;
    try {
      const resp = await AuthService.loginStudent(this.loginName, this.password, this.verificationId,
        this.verificationAnswer);
      SessionStore.applyLogin(resp.user, resp.menus, resp.counsellorLabel, resp.captcha);
      AppStorage.setOrCreate('userName', resp.user.name);
      AppStorage.setOrCreate('isLogged', true);
      ToastUtil.success('登录成功');
    } catch (err) {
      if (err instanceof ApiBusinessError && err.code === '1005') {
        ToastUtil.error(err.message.length > 0 ? err.message : '验证码错误');
      } else {
        ErrHandler.handle(err);
        if (this.captchaEnabled) {
          await this.refreshCaptcha();
        }
      }
    }
    this.loading = false;
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 165,
          colors: [['#08306B', 0.0], ['#1565C0', 0.5], ['#4FC3F7', 1.0]]
        })
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])

      Column()
        .width(320)
        .height(320)
        .radialGradient({
          center: [160, 160],
          radius: 160,
          colors: [['#8C4FC3F7', 0.0], ['#004FC3F7', 1.0]]
        })
        .position({ x: -60, y: 40 })

      Column()
        .width(260)
        .height(260)
        .radialGradient({
          center: [130, 130],
          radius: 130,
          colors: [['#6600E5FF', 0.0], ['#0000E5FF', 1.0]]
        })
        .position({ x: 220, y: 300 })

      Scroll() {
        Column() {
          Text(AppConfig.APP_TITLE)
            .fontSize(32)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 72 })
          Text('校园智慧学工服务平台')
            .fontSize(14)
            .fontColor('#D6E4F5')
            .margin({ top: 10 })

          Column() {
            this.fieldLabel('学校')
            if (this.schoolName.length === 0) {
              TextInput({ placeholder: '请输入学校代码(5位数字)', text: this.schoolCode })
                .type(InputType.Number)
                .maxLength(5)
                .height(48)
                .backgroundColor(UiStyle.GLASS_INPUT)
                .borderRadius(12)
                .border({ width: 1, color: '#66FFFFFF' })
                .onChange((value: string) => {
                  this.onSchoolCodeChange(value);
                })
            } else {
              Row() {
                Text(this.schoolName).fontSize(16).fontColor('#1A1A1A').layoutWeight(1)
                Text('✕').fontSize(16).fontColor('#8A8A8E').padding(6).onClick(() => {
                  this.clearSchool();
                })
              }
              .height(48)
              .width('100%')
              .padding({ left: 14, right: 10 })
              .backgroundColor(UiStyle.GLASS_CARD_STRONG)
              .borderRadius(12)
              .border({ width: 1, color: '#66FFFFFF' })
            }

            if (this.captchaEnabled) {
              this.fieldLabel('验证码')
              Row() {
                TextInput({ placeholder: '请输入算式结果', text: this.verificationAnswer })
                  .maxLength(8)
                  .height(48)
                  .layoutWeight(1)
                  .backgroundColor(UiStyle.GLASS_INPUT)
                  .borderRadius(12)
                  .border({ width: 1, color: '#66FFFFFF' })
                  .onChange((value: string) => {
                    this.verificationAnswer = value;
                  })
                this.captchaBox()
              }
            }

            this.fieldLabel('用户名')
            TextInput({ placeholder: '请输入学号/教工号/员工号', text: this.loginName })
              .height(48)
              .backgroundColor(UiStyle.GLASS_INPUT)
              .borderRadius(12)
              .border({ width: 1, color: '#66FFFFFF' })
              .onChange((value: string) => {
                this.loginName = value;
              })

            this.fieldLabel('密码')
            Row() {
              TextInput({ placeholder: '请输入密码', text: this.password })
                .type(this.showPassword ? InputType.Normal : InputType.Password)
                .height(48)
                .layoutWeight(1)
                .backgroundColor(UiStyle.GLASS_INPUT)
                .borderRadius(12)
                .border({ width: 1, color: '#66FFFFFF' })
                .onChange((value: string) => {
                  this.password = value;
                })
              Text(this.showPassword ? '隐藏' : '显示')
                .fontSize(14)
                .fontColor('#1976D2')
                .padding(8)
                .onClick(() => {
                  this.showPassword = !this.showPassword;
                })
            }

            Button(this.loading ? '登录中...' : '登 录')
              .width('100%')
              .height(52)
              .margin({ top: 28 })
              .fontSize(17)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
              .linearGradient({
                angle: 135,
                colors: [['#4FC3F7', 0.0], ['#1976D2', 0.55], ['#1565C0', 1.0]]
              })
              .opacity(this.loading ? 0.6 : 1)
              .borderRadius(UiStyle.RADIUS_BUTTON)
              .shadow({ radius: 22, color: UiStyle.GLOW_PRIMARY, offsetY: 10 })
              .scale({ x: this.btnPressed ? 0.97 : 1, y: this.btnPressed ? 0.97 : 1 })
              .animation({ duration: 260, curve: curves.springMotion(0.3, 0.9) })
              .onTouch((event: TouchEvent) => {
                if (event.type === TouchType.Down) {
                  this.btnPressed = true;
                } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                  this.btnPressed = false;
                }
              })
              .onClick(() => {
                this.onSubmit();
              })
          }
          .width('100%')
          .padding(22)
          .backgroundColor(UiStyle.GLASS_CARD_STRONG)
          .backgroundBlurStyle(BlurStyle.Thick)
          .borderRadius(28)
          .border({ width: 1, color: UiStyle.GLASS_BORDER })
          .margin({ top: 36 })
          .shadow({ radius: 30, color: UiStyle.SHADOW_FLOAT, offsetY: 16 })
          .opacity(this.shown ? 1 : 0)
          .translate({ y: this.shown ? 0 : 26 })
          .animation({ duration: 460, curve: curves.springMotion(0.42, 0.82) })
          .onAppear(() => {
            this.shown = true;
          })

          Row() {
            Text('用户协议').fontSize(12).fontColor('#D6E9FF').onClick(() => {
              ToastUtil.info('功能开发中');
            })
            Text(' | ').fontSize(12).fontColor('#9FC3E8')
            Text('隐私政策').fontSize(12).fontColor('#D6E9FF').onClick(() => {
              ToastUtil.info('功能开发中');
            })
          }.margin({ top: 28 })

          Text(AppConfig.APP_TITLE + ' v' + AppConfig.APP_VERSION).fontSize(12).fontColor('#BBDEFB').margin({ top: 10, bottom: 24 })
        }
        .width('100%')
        .padding({ left: 26, right: 26 })
      }
      .width('100%')
      .height('100%')
      .padding({ top: this.safeTop, bottom: this.safeBottom })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  fieldLabel(text: string) {
    Text(text)
      .fontSize(14)
      .fontColor('#5A5A5E')
      .width('100%')
      .textAlign(TextAlign.Start)
      .margin({ top: 16, bottom: 8 })
  }

  @Builder
  captchaBox() {
    if (this.captchaImage.length > 0) {
      Image('data:image/png;base64,' + this.captchaImage)
        .width(96)
        .height(48)
        .objectFit(ImageFit.Contain)
        .borderRadius(10)
        .border({ width: 1, color: '#E0E0E0' })
        .margin({ left: 10 })
        .onClick(() => {
          this.refreshCaptcha();
        })
    } else {
      Row() {
        Text('点击刷新').fontSize(12).fontColor('#8A8A8E')
      }
      .width(96)
      .height(48)
      .justifyContent(FlexAlign.Center)
      .borderRadius(10)
      .border({ width: 1, color: '#E0E0E0', style: BorderStyle.Dashed })
      .margin({ left: 10 })
      .onClick(() => {
        this.refreshCaptcha();
      })
    }
  }
}
