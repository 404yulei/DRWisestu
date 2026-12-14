import { StuInfoService } from '../service/StuInfoService';
import { ErrHandler } from '../common/ErrHandler';
import { UiStyle } from '../common/UiStyle';
import { SystemBar } from '../common/SystemBar';
import { AmbientBackdrop } from '../components/AmbientBackdrop';
import { EmptyView } from '../components/EmptyView';
import { hdsMaterial, HdsNavDestination, ScrollEffectType } from '@kit.UIDesignKit';
import { curves } from '@kit.ArkUI';

@Component
export struct MyInfoPage {
  private navStack: NavPathStack = new NavPathStack();
  private contentScroller: Scroller = new Scroller();
  @State record: Record<string, Object> = {};
  @State loaded: boolean = false;
  @State loadFailed: boolean = false;
  @State shown: boolean = false;
  @StorageProp('safeTop') safeTop: number = 0;
  @StorageProp('safeBottom') safeBottom: number = 0;

  aboutToAppear(): void {
    SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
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

  private pickAny(keys: string[]): string {
    for (let i = 0; i < keys.length; i++) {
      const value: string = this.pick(keys[i]);
      if (value.length > 0) {
        return value;
      }
    }
    return '';
  }

  private studentName(): string {
    return this.pickAny(['name', 'student_name']);
  }

  private studentNo(): string {
    return this.pickAny(['login_name', 'student_no', 'stu_no']);
  }

  build() {
    HdsNavDestination() {
      Stack({ alignContent: Alignment.TopStart }) {
        AmbientBackdrop()

        Column() {
          Scroll(this.contentScroller) {
            Column() {
              if (this.loaded) {
                this.identityCard()
                this.basicCard()
                this.contactCard()
                this.otherCard()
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
            .padding({ left: 16, right: 16, top: this.safeTop + 64, bottom: this.safeBottom + 24 })
          }
          .layoutWeight(1)
          .align(Alignment.Top)
          .scrollBar(BarState.Off)
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        }
        .width('100%')
        .height('100%')
      }
      .width('100%')
      .height('100%')
    }
    .titleBar({
      content: {
        title: {
          mainTitle: '我的信息'
        }
      },
      style: {
        scrollEffectOpts: {
          enableScrollEffect: true,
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
      this.load();
    })
  }

  @Builder
  identityCard() {
    Row() {
      Column() {
        Text(this.studentName().length > 0 ? this.studentName().substring(0, 1) : '我')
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
        Text(this.studentName().length > 0 ? this.studentName() : '学生')
          .fontSize(19)
          .fontColor(UiStyle.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Text(this.studentNo().length > 0 ? this.studentNo() : '-')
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
  basicCard() {
    Column() {
      Text('基本信息').fontSize(15).fontColor(UiStyle.TEXT_PRIMARY).fontWeight(FontWeight.Bold)
        .width('100%').margin({ bottom: 4 })
      if (this.pickAny(['name', 'student_name']).length > 0) {
        this.infoRow('姓名', this.pickAny(['name', 'student_name']))
      }
      if (this.pickAny(['sex_name', 'sex', 'gender_name']).length > 0) {
        this.infoRow('性别', this.pickAny(['sex_name', 'sex', 'gender_name']))
      }
      if (this.pickAny(['dep_name', 'department_name', 'college_name']).length > 0) {
        this.infoRow('学院', this.pickAny(['dep_name', 'department_name', 'college_name']))
      }
      if (this.pickAny(['major_name', 'specialty_name']).length > 0) {
        this.infoRow('专业', this.pickAny(['major_name', 'specialty_name']))
      }
      if (this.pickAny(['class_name', 'cls_name']).length > 0) {
        this.infoRow('班级', this.pickAny(['class_name', 'cls_name']))
      }
      if (this.pickAny(['grade_name']).length > 0) {
        this.infoRow('年级', this.pickAny(['grade_name']))
      }
      if (this.pickAny(['education_level_name', 'edu_level_name', 'education_name']).length > 0) {
        this.infoRow('学历', this.pickAny(['education_level_name', 'edu_level_name', 'education_name']))
      }
      if (this.pickAny(['school_roll_status_name', 'school_roll_status']).length > 0) {
        this.infoRow('学籍状态', this.pickAny(['school_roll_status_name', 'school_roll_status']))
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
    .animation({ duration: 420, delay: 70, curve: curves.springMotion(0.42, 0.82) })





    Column() {
      Text('基本信息').fontSize(15).fontColor(UiStyle.TEXT_PRIMARY).fontWeight(FontWeight.Bold)
        .width('100%').margin({ bottom: 4 })
      if (this.pickAny(['name', 'student_name']).length > 0) {
        this.infoRow('姓名', this.pickAny(['name', 'student_name']))
      }
      if (this.pickAny(['sex_name', 'sex', 'gender_name']).length > 0) {
        this.infoRow('性别', this.pickAny(['sex_name', 'sex', 'gender_name']))
      }
      if (this.pickAny(['dep_name', 'department_name', 'college_name']).length > 0) {
        this.infoRow('学院', this.pickAny(['dep_name', 'department_name', 'college_name']))
      }
      if (this.pickAny(['major_name', 'specialty_name']).length > 0) {
        this.infoRow('专业', this.pickAny(['major_name', 'specialty_name']))
      }
      if (this.pickAny(['class_name', 'cls_name']).length > 0) {
        this.infoRow('班级', this.pickAny(['class_name', 'cls_name']))
      }
      if (this.pickAny(['grade_name']).length > 0) {
        this.infoRow('年级', this.pickAny(['grade_name']))
      }
      if (this.pickAny(['education_level_name', 'edu_level_name', 'education_name']).length > 0) {
        this.infoRow('学历', this.pickAny(['education_level_name', 'edu_level_name', 'education_name']))
      }
      if (this.pickAny(['school_roll_status_name', 'school_roll_status']).length > 0) {
        this.infoRow('学籍状态', this.pickAny(['school_roll_status_name', 'school_roll_status']))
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
    .animation({ duration: 420, delay: 70, curve: curves.springMotion(0.42, 0.82) })
    Column() {
      Text('基本信息').fontSize(15).fontColor(UiStyle.TEXT_PRIMARY).fontWeight(FontWeight.Bold)
        .width('100%').margin({ bottom: 4 })
      if (this.pickAny(['name', 'student_name']).length > 0) {
        this.infoRow('姓名', this.pickAny(['name', 'student_name']))
      }
      if (this.pickAny(['sex_name', 'sex', 'gender_name']).length > 0) {
        this.infoRow('性别', this.pickAny(['sex_name', 'sex', 'gender_name']))
      }
      if (this.pickAny(['dep_name', 'department_name', 'college_name']).length > 0) {
        this.infoRow('学院', this.pickAny(['dep_name', 'department_name', 'college_name']))
      }
      if (this.pickAny(['major_name', 'specialty_name']).length > 0) {
        this.infoRow('专业', this.pickAny(['major_name', 'specialty_name']))
      }
      if (this.pickAny(['class_name', 'cls_name']).length > 0) {
        this.infoRow('班级', this.pickAny(['class_name', 'cls_name']))
      }
      if (this.pickAny(['grade_name']).length > 0) {
        this.infoRow('年级', this.pickAny(['grade_name']))
      }
      if (this.pickAny(['education_level_name', 'edu_level_name', 'education_name']).length > 0) {
        this.infoRow('学历', this.pickAny(['education_level_name', 'edu_level_name', 'education_name']))
      }
      if (this.pickAny(['school_roll_status_name', 'school_roll_status']).length > 0) {
        this.infoRow('学籍状态', this.pickAny(['school_roll_status_name', 'school_roll_status']))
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
    .animation({ duration: 420, delay: 70, curve: curves.springMotion(0.42, 0.82) })
    Column() {
      Text('基本信息').fontSize(15).fontColor(UiStyle.TEXT_PRIMARY).fontWeight(FontWeight.Bold)
        .width('100%').margin({ bottom: 4 })
      if (this.pickAny(['name', 'student_name']).length > 0) {
        this.infoRow('姓名', this.pickAny(['name', 'student_name']))
      }
      if (this.pickAny(['sex_name', 'sex', 'gender_name']).length > 0) {
        this.infoRow('性别', this.pickAny(['sex_name', 'sex', 'gender_name']))
      }
      if (this.pickAny(['dep_name', 'department_name', 'college_name']).length > 0) {
        this.infoRow('学院', this.pickAny(['dep_name', 'department_name', 'college_name']))
      }
      if (this.pickAny(['major_name', 'specialty_name']).length > 0) {
        this.infoRow('专业', this.pickAny(['major_name', 'specialty_name']))
      }
      if (this.pickAny(['class_name', 'cls_name']).length > 0) {
        this.infoRow('班级', this.pickAny(['class_name', 'cls_name']))
      }
      if (this.pickAny(['grade_name']).length > 0) {
        this.infoRow('年级', this.pickAny(['grade_name']))
      }
      if (this.pickAny(['education_level_name', 'edu_level_name', 'education_name']).length > 0) {
        this.infoRow('学历', this.pickAny(['education_level_name', 'edu_level_name', 'education_name']))
      }
      if (this.pickAny(['school_roll_status_name', 'school_roll_status']).length > 0) {
        this.infoRow('学籍状态', this.pickAny(['school_roll_status_name', 'school_roll_status']))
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
    .animation({ duration: 420, delay: 70, curve: curves.springMotion(0.42, 0.82) })
  }

  @Builder
  contactCard() {
    Column() {
      Text('联系方式').fontSize(15).fontColor(UiStyle.TEXT_PRIMARY).fontWeight(FontWeight.Bold)
        .width('100%').margin({ bottom: 4 })
      if (this.pickAny(['mob', 'mobile', 'phone']).length > 0) {
        this.infoRow('手机号', this.pickAny(['mob', 'mobile', 'phone']))
      }
      if (this.pickAny(['email', 'mail']).length > 0) {
        this.infoRow('邮箱', this.pickAny(['email', 'mail']))
      }
      if (this.pickAny(['room_no', 'room_name', 'dorm_name', 'dormitory']).length > 0) {
        this.infoRow('宿舍', this.pickAny(['room_no', 'room_name', 'dorm_name', 'dormitory']))
      }
      if (this.pickAny(['counsellor_name', 'teacher_name']).length > 0) {
        this.infoRow('辅导员', this.pickAny(['counsellor_name', 'teacher_name']))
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
  otherCard() {
    Column() {
      Text('其他信息').fontSize(15).fontColor(UiStyle.TEXT_PRIMARY).fontWeight(FontWeight.Bold)
        .width('100%').margin({ bottom: 4 })
      if (this.pickAny(['id_card', 'idcard', 'cert_no']).length > 0) {
        this.infoRow('身份证号', this.pickAny(['id_card', 'idcard', 'cert_no']))
      }
      if (this.pickAny(['birthday', 'birth_date']).length > 0) {
        this.infoRow('出生日期', this.pickAny(['birthday', 'birth_date']))
      }
      if (this.pickAny(['native_place', 'native_name']).length > 0) {
        this.infoRow('籍贯', this.pickAny(['native_place', 'native_name']))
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
    .animation({ duration: 420, delay: 190, curve: curves.springMotion(0.42, 0.82) })
  }

  @Builder
  infoRow(label: string, value: string) {
    Row() {
      Text(label).fontSize(13).fontColor(UiStyle.TEXT_HINT).width(90)
      Text(value).fontSize(13).fontColor('#333333').layoutWeight(1)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding({ top: 7, bottom: 7 })
  }
}
