import { common } from '@kit.AbilityKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { fileIo } from '@kit.CoreFileKit';
import { uiMaterial, curves } from '@kit.ArkUI';
import {
  DtAttachment,
  DtAttachmentPayload,
  DtInsertLeaveReq,
  DtLeaveTypeOption,
  DtLocationInfo
} from '../model/LeaveModels';
import { LeaveService } from '../service/LeaveService';
import { UploadService } from '../service/UploadService';
import { LocationService } from '../service/LocationService';
import { SessionStore } from '../common/SessionStore';
import { ErrHandler } from '../common/ErrHandler';
import { ToastUtil } from '../common/utils/ToastUtil';
import { AppConfig } from '../common/AppConfig';
import { UiStyle } from '../common/UiStyle';
import { SystemBar } from '../common/SystemBar';
import { DateTimeUtil } from '../common/utils/DateTimeUtil';
import { AmbientBackdrop } from '../components/AmbientBackdrop';
import { hdsMaterial, HdsNavDestination, ScrollEffectType } from '@kit.UIDesignKit';

@Component
export struct LeaveNewPage {
  private navStack: NavPathStack = new NavPathStack();
  private contentScroller: Scroller = new Scroller();
  @State typeOptions: DtLeaveTypeOption[] = [];
  @State typesLoading: boolean = true;
  @State selectOptions: SelectOption[] = [];
  @State selectedIndex: number = -1;
  @State selectedLabel: string = '';
  @State beginTime: string = '';
  @State endTime: string = '';
  @State walkOut: boolean = false;
  @State cityOut: boolean = false;
  @State provinceOut: boolean = false;
  @State reasonText: string = '';
  @State contact: string = '';
  @State attachments: DtAttachment[] = [];
  @State locationText: string = '定位中...';
  @State locating: boolean = false;
  @State submitting: boolean = false;
  @State shown: boolean = false;
  @State btnPressed: boolean = false;
  @StorageProp('safeTop') safeTop: number = 0;
  @StorageProp('safeBottom') safeBottom: number = 0;
  private locationInfo: DtLocationInfo | null = null;

  aboutToAppear(): void {
    SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
    this.loadTypes();
    this.doLocate();
  }

  private editPermitOfLeave(): boolean {
    const menus = SessionStore.menus;
    for (let i = 0; i < menus.length; i++) {
      if (menus[i].id === 'leave') {
        return menus[i].edit_permit;
      }
    }
    return false;
  }

  private async loadTypes(): Promise<void> {
    this.typesLoading = true;
    try {
      const list = await LeaveService.getLeaveTypes(this.editPermitOfLeave());
      this.typeOptions = list;
      const opts: SelectOption[] = [];
      for (let i = 0; i < list.length; i++) {
        opts.push({ value: list[i].label });
      }
      this.selectOptions = opts;
      if (list.length === 0) {
        ToastUtil.error('请假类型加载失败，请稍后重试');
      }
    } catch (err) {
      ErrHandler.handle(err);
    }
    this.typesLoading = false;
  }

  private typePlaceholder(): string {
    if (this.selectedLabel.length > 0) {
      return this.selectedLabel;
    }
    if (this.typesLoading) {
      return '加载中...';
    }
    return this.typeOptions.length > 0 ? '请选择' : '暂无可选类型';
  }

  private canSelectType(): boolean {
    return !this.typesLoading && this.typeOptions.length > 0;
  }

  private async doLocate(): Promise<void> {
    if (this.locating) {
      return;
    }
    this.locating = true;
    this.locationText = '定位中...';
    try {
      const hostContext = this.getUIContext().getHostContext();
      if (hostContext === undefined) {
        this.locationInfo = null;
        this.locationText = '定位失败，可点击重新定位';
        this.locating = false;
        return;
      }
      const granted = await LocationService.ensurePermission(hostContext as common.UIAbilityContext);
      if (!granted) {
        this.locationInfo = null;
        this.locationText = '定位权限未开启，可点击重新定位';
        this.locating = false;
        return;
      }
      const info = await LocationService.locate();
      this.locationInfo = info;
      if (info.address.length > 0) {
        this.locationText = info.address;
      } else {
        this.locationText = '已获取当前位置（地址解析失败，可点击重新定位）';
      }
    } catch (err) {
      this.locationInfo = null;
      this.locationText = '定位失败，可点击重新定位';
    }
    this.locating = false;
  }

  private pickDateTime(isBegin: boolean): void {
    DatePickerDialog.show({
      start: new Date(2020, 0, 1),
      end: new Date(2035, 11, 31),
      selected: new Date(),
      onDateAccept: (value: Date) => {
        const dateStr: string = DateTimeUtil.formatDate(value);
        this.pickTime(dateStr, isBegin);
      }
    });
  }

  private pickTime(dateStr: string, isBegin: boolean): void {
    TimePickerDialog.show({
      selected: new Date(),
      useMilitaryTime: true,
      onAccept: (value: TimePickerResult) => {
        const timeStr: string = DateTimeUtil.pad2(value.hour) + ':' + DateTimeUtil.pad2(value.minute);
        const full: string = dateStr + ' ' + timeStr;
        if (isBegin) {
          this.beginTime = full;
        } else {
          this.endTime = full;
        }
      }
    });
  }

  private onWalkOutChange(isOn: boolean): void {
    this.walkOut = isOn;
    if (!isOn) {
      this.cityOut = false;
      this.provinceOut = false;
    }
  }

  private onCityOutChange(isOn: boolean): void {
    this.cityOut = isOn;
    if (isOn) {
      this.walkOut = true;
    } else {
      this.provinceOut = false;
    }
  }

  private onProvinceOutChange(isOn: boolean): void {
    this.provinceOut = isOn;
    if (isOn) {
      this.cityOut = true;
      this.walkOut = true;
    }
  }

  private isValidImage(uri: string): boolean {
    const lower: string = uri.toLowerCase();
    let extOk = false;
    for (let i = 0; i < AppConfig.PICTURE_EXTS.length; i++) {
      if (lower.indexOf('.' + AppConfig.PICTURE_EXTS[i]) >= 0) {
        extOk = true;
        break;
      }
    }
    if (!extOk) {
      return false;
    }
    try {
      const stat = fileIo.statSync(uri);
      if (stat.size > AppConfig.MAX_PICTURE_SIZE) {
        ToastUtil.error('图片超过5M限制');
        return false;
      }
    } catch (err) {
      // 无法读取大小则放行
    }
    return true;
  }

  private async uploadOne(uri: string): Promise<void> {
    const name: string = 'image_' + Date.now().toString() + '.jpg';
    try {
      const attachment = await UploadService.uploadImage(uri, name);
      const next: DtAttachment[] = this.attachments.slice();
      next.push(attachment);
      this.attachments = next;
    } catch (err) {
      ErrHandler.handle(err);
    }
  }

  private async pickImages(): Promise<void> {
    if (this.attachments.length >= AppConfig.MAX_PICTURE_COUNT) {
      ToastUtil.error('最多可上传4张图片');
      return;
    }
    try {
      const picker = new photoAccessHelper.PhotoViewPicker();
      const options = new photoAccessHelper.PhotoSelectOptions();
      options.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      options.maxSelectNumber = AppConfig.MAX_PICTURE_COUNT - this.attachments.length;
      const result = await picker.select(options);
      const uris: string[] = result.photoUris;
      for (let i = 0; i < uris.length; i++) {
        if (this.attachments.length >= AppConfig.MAX_PICTURE_COUNT) {
          break;
        }
        const uri: string = uris[i];
        if (!this.isValidImage(uri)) {
          ToastUtil.error('1份文件不符合格式限制！');
          continue;
        }
        await this.uploadOne(uri);
      }
    } catch (err) {
      // 用户取消选择
    }
  }

  private removeAttachment(index: number): void {
    const next: DtAttachment[] = this.attachments.slice();
    next.splice(index, 1);
    this.attachments = next;
  }

  private imageSrc(attachment: DtAttachment): string {
    if (attachment.localUri.length > 0) {
      return attachment.localUri;
    }
    if (attachment.link.length > 0) {
      return SessionStore.server + attachment.link;
    }
    return '';
  }

  private buildAttachmentJson(): string {
    if (this.attachments.length === 0) {
      return '';
    }
    const list: DtAttachmentPayload[] = [];
    for (let i = 0; i < this.attachments.length; i++) {
      const payload = new DtAttachmentPayload();
      payload.srcname = this.attachments[i].srcname;
      payload.servername = this.attachments[i].servername;
      payload.link = this.attachments[i].link;
      list.push(payload);
    }
    return JSON.stringify(list);
  }

  private async onSubmit(): Promise<void> {
    if (this.submitting) {
      return;
    }
    if (this.selectedIndex < 0) {
      ToastUtil.error('请选择请假类型');
      return;
    }
    if (this.beginTime.length === 0) {
      ToastUtil.error('请选择开始时间');
      return;
    }
    if (this.endTime.length === 0) {
      ToastUtil.error('请选择结束时间');
      return;
    }
    if (this.reasonText.trim().length === 0) {
      ToastUtil.error('请填写请假原因');
      return;
    }
    if (this.cityOut && !this.walkOut) {
      ToastUtil.error('需要出市时请先选择需要离校');
      return;
    }
    if (this.provinceOut && !this.cityOut) {
      ToastUtil.error('需要出省时请先选择需要出市');
      return;
    }
    if (this.provinceOut && !this.walkOut) {
      ToastUtil.error('需要出省时请先选择需要离校');
      return;
    }
    if (this.beginTime >= this.endTime) {
      ToastUtil.error('开始时间必须早于结束时间');
      return;
    }
    if (!AppConfig.MOCK_ENABLED && AppConfig.READ_ONLY) {
      ToastUtil.error('只读联调模式：已禁止提交真实请假');
      return;
    }
    this.submitting = true;
    try {
      const typeId: string = this.typeOptions[this.selectedIndex].value;
      await LeaveService.getPassAndLimit(typeId, this.beginTime, this.endTime);
      const user = SessionStore.userInfo;
      const req = new DtInsertLeaveReq();
      req.student_no = user === null ? '' : user.login_name;
      req.student_name = user === null ? '' : user.name;
      req.leave_type_id = typeId;
      req.begin_time = this.beginTime;
      req.end_time = this.endTime;
      req.walk_out = this.walkOut ? 1 : 0;
      req.city_out = this.cityOut ? '1' : '0';
      req.province_out = this.provinceOut ? '1' : '0';
      req.reason = this.reasonText;
      req.contact = this.contact;
      req.attachment = this.buildAttachmentJson();
      req.location = this.locationInfo === null ? '' : this.locationInfo.toJsonString();
      await LeaveService.insertLeave(req);
      ToastUtil.success('提交成功');
      this.navStack.pop();
    } catch (err) {
      ErrHandler.handle(err);
    }
    this.submitting = false;
  }

  build() {
    HdsNavDestination() {
      Stack({ alignContent: Alignment.TopStart }) {
        AmbientBackdrop()

        Column() {
          Scroll(this.contentScroller) {
            Column() {
              Column()
                .width('100%')
                .height(this.safeTop + 56 + 8)

              if (!AppConfig.MOCK_ENABLED && AppConfig.READ_ONLY) {
                Row() {
                  Text('只读联调模式：仅查询真实数据，不会提交或修改任何内容')
                    .fontSize(12)
                    .fontColor('#B26A00')
                    .layoutWeight(1)
                    .maxLines(2)
                }
                .width('100%')
                .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                .backgroundColor('#CCFFF7E6')
                .borderRadius(12)
                .border({ width: 1, color: '#33B26A00' })
                .margin({ bottom: 12 })
              }

              Column() {
                this.labelFirstRequired('请假类型')
                Select(this.selectOptions)
                  .selected(this.selectedIndex)
                  .value(this.typePlaceholder())
                  .enabled(this.canSelectType())
                  .width('100%')
                  .height(46)
                  .backgroundColor(UiStyle.GLASS_INPUT)
                  .borderRadius(UiStyle.RADIUS_INPUT)
                  .border({ width: 1, color: '#66FFFFFF' })
                  .systemMaterial(new uiMaterial.ImmersiveMaterial({
                    style: uiMaterial.ImmersiveStyle.ULTRA_THIN,
                    interactive: true,
                    lightEffect: { color: undefined }
                  }))
                  .menuSystemMaterial(new uiMaterial.ImmersiveMaterial())
                  .onSelect((index: number, value: string) => {
                    this.selectedIndex = index;
                    this.selectedLabel = value;
                  })

                this.labelRequired('开始时间')
                this.beginTimeField()

                this.labelRequired('结束时间')
                this.endTimeField()

                this.labelPlain('离校/出市/出省')
                this.walkOutRow()
                Divider().color('#14000000')
                this.cityOutRow()
                Divider().color('#14000000')
                this.provinceOutRow()

                this.labelRequired('请假原因')
                TextArea({ placeholder: '请填写请假原因', text: this.reasonText })
                  .height(96)
                  .width('100%')
                  .backgroundColor(UiStyle.GLASS_INPUT)
                  .borderRadius(10)
                  .border({ width: 1, color: '#66FFFFFF' })
                  .onChange((value: string) => {
                    this.reasonText = value;
                  })
              }
              .width('100%')
              .padding(16)
              .backgroundColor(UiStyle.GLASS_CARD_STRONG)
              .backgroundBlurStyle(BlurStyle.Thin)
              .borderRadius(UiStyle.RADIUS_SECTION)
              .border({ width: 1, color: UiStyle.GLASS_BORDER })
              .shadow({ radius: 20, color: UiStyle.SHADOW_CARD, offsetY: 10 })

              Column() {
                this.labelFirstRequired('紧急联系人')
                TextInput({ placeholder: '请输入紧急联系人电话', text: this.contact })
                  .height(46)
                  .width('100%')
                  .margin({ top: 8 })
                  .backgroundColor(UiStyle.GLASS_INPUT)
                  .borderRadius(10)
                  .border({ width: 1, color: '#66FFFFFF' })
                  .type(InputType.PhoneNumber)
                  .onChange((value: string) => {
                    this.contact = value;
                  })

                Row() {
                  Text('添加附件').fontSize(15).fontColor(UiStyle.TEXT_PRIMARY).layoutWeight(1)
                  Text('图片支持 .jpg/.png/.jpeg，每张5M以内')
                    .fontSize(11)
                    .fontColor(UiStyle.TEXT_HINT)
                    .maxLines(2)
                    .textAlign(TextAlign.End)
                    .width('48%')
                }
                .width('100%')
                .margin({ top: 16 })

                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(this.attachments, (item: DtAttachment, index: number) => {
                    Stack({ alignContent: Alignment.TopEnd }) {
                      Image(this.imageSrc(item))
                        .width(76)
                        .height(76)
                        .borderRadius(8)
                        .objectFit(ImageFit.Cover)
                        .backgroundColor('#EEEEEE')
                      Text('✕')
                        .fontSize(12)
                        .fontColor(Color.White)
                        .width(20)
                        .height(20)
                        .textAlign(TextAlign.Center)
                        .backgroundColor('#99000000')
                        .borderRadius(10)
                        .onClick(() => {
                          this.removeAttachment(index);
                        })
                    }
                    .width(76)
                    .height(76)
                    .margin({ right: 10, top: 10 })
                  }, (item: DtAttachment, index: number) => item.servername + index.toString())
                  if (this.attachments.length < AppConfig.MAX_PICTURE_COUNT) {
                    Column() {
                      Text('+').fontSize(26).fontColor(UiStyle.TEXT_HINT)
                    }
                    .width(76)
                    .height(76)
                    .justifyContent(FlexAlign.Center)
                    .borderRadius(8)
                    .border({ width: 1, color: '#DDDDDD', style: BorderStyle.Dashed })
                    .margin({ top: 10 })
                    .onClick(() => {
                      this.pickImages();
                    })
                  }
                }
                .width('100%')
              }
              .width('100%')
              .padding(16)
              .backgroundColor(UiStyle.GLASS_CARD_STRONG)
              .backgroundBlurStyle(BlurStyle.Thin)
              .borderRadius(UiStyle.RADIUS_SECTION)
              .border({ width: 1, color: UiStyle.GLASS_BORDER })
              .shadow({ radius: 20, color: UiStyle.SHADOW_CARD, offsetY: 10 })
              .margin({ top: 12 })

              Column() {
                Row() {
                  Text('定位').fontSize(15).fontColor(UiStyle.TEXT_PRIMARY).layoutWeight(1)
                  Text('重新定位')
                    .fontSize(14)
                    .fontColor(UiStyle.PRIMARY)
                    .opacity(this.locating ? 0.4 : 1)
                    .onClick(() => {
                      if (!this.locating) {
                        this.doLocate();
                      }
                    })
                }
                .width('100%')

                Row() {
                  if (this.locating) {
                    LoadingProgress().width(16).height(16).color(UiStyle.PRIMARY).margin({ right: 6 })
                  }
                  Text(this.locationText)
                    .fontSize(13)
                    .fontColor(UiStyle.TEXT_SECONDARY)
                    .layoutWeight(1)
                    .maxLines(2)
                }
                .width('100%')
                .margin({ top: 8 })
              }
              .width('100%')
              .padding(16)
              .backgroundColor(UiStyle.GLASS_CARD_STRONG)
              .backgroundBlurStyle(BlurStyle.Thin)
              .borderRadius(UiStyle.RADIUS_SECTION)
              .border({ width: 1, color: UiStyle.GLASS_BORDER })
              .shadow({ radius: 20, color: UiStyle.SHADOW_CARD, offsetY: 10 })
              .margin({ top: 12 })

              Column()
                .width('100%')
                .height(16)
            }
            .width('100%')
            .padding({ left: 16, right: 16 })
            .opacity(this.shown ? 1 : 0)
            .translate({ y: this.shown ? 0 : 20 })
            .animation({ duration: 420, curve: curves.springMotion(0.42, 0.82) })
            .onAppear(() => {
              this.shown = true;
            })
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .align(Alignment.Top)

          this.footerBar()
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
          mainTitle: '我要请假'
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
  }

  @Builder
  footerBar() {
    Row({ space: 12 }) {
      Button('取消')
        .layoutWeight(2)
        .height(48)
        .fontColor(UiStyle.TEXT_SECONDARY)
        .backgroundColor(UiStyle.GLASS_INPUT)
        .borderRadius(UiStyle.RADIUS_BUTTON)
        .border({ width: 1, color: '#66FFFFFF' })
        .onClick(() => {
          this.navStack.pop();
        })
      Button(this.submitting ? '提交中...' : '提交请假')
        .layoutWeight(3)
        .height(48)
        .fontColor(Color.White)
        .linearGradient({
          angle: 135,
          colors: [['#4FC3F7', 0.0], ['#1976D2', 0.55], ['#1565C0', 1.0]]
        })
        .enabled(!this.submitting)
        .opacity(this.submitting ? 0.6 : 1)
        .borderRadius(UiStyle.RADIUS_BUTTON)
        .shadow({ radius: 18, color: UiStyle.GLOW_PRIMARY, offsetY: 8 })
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
          this.onSubmit();
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 8, bottom: this.safeBottom + 8 })
    .backgroundColor('#CCF3F8FF')
    .systemMaterial(new uiMaterial.ImmersiveMaterial({
      style: uiMaterial.ImmersiveStyle.REGULAR,
      interactive: true,
      lightEffect: { color: undefined }
    }))
    .border({ width: { top: 1 }, color: { top: UiStyle.HAIRLINE } })
  }

  @Builder
  labelFirstRequired(text: string) {
    Row() {
      Text('*').fontSize(14).fontColor('#E53935')
      Text(text).fontSize(14).fontColor(UiStyle.TEXT_SECONDARY).margin({ left: 2 })
    }
    .width('100%')
    .margin({ bottom: 8 })
  }

  @Builder
  labelRequired(text: string) {
    Row() {
      Text('*').fontSize(14).fontColor('#E53935')
      Text(text).fontSize(14).fontColor(UiStyle.TEXT_SECONDARY).margin({ left: 2 })
    }
    .width('100%')
    .margin({ top: 14, bottom: 8 })
  }

  @Builder
  labelPlain(text: string) {
    Text(text).fontSize(14).fontColor(UiStyle.TEXT_SECONDARY).width('100%').margin({ top: 16, bottom: 4 })
  }

  @Builder
  beginTimeField() {
    Row() {
      Text(this.beginTime.length > 0 ? this.beginTime : '请选择时间')
        .fontSize(15)
        .fontColor(this.beginTime.length > 0 ? UiStyle.TEXT_PRIMARY : '#B0B0B0')
        .layoutWeight(1)
      Text('选择').fontSize(14).fontColor(UiStyle.PRIMARY)
    }
    .width('100%')
    .height(46)
    .padding({ left: 12, right: 12 })
    .backgroundColor(UiStyle.GLASS_INPUT)
    .borderRadius(10)
    .border({ width: 1, color: '#66FFFFFF' })
    .onClick(() => {
      this.pickDateTime(true);
    })
  }

  @Builder
  endTimeField() {
    Row() {
      Text(this.endTime.length > 0 ? this.endTime : '请选择时间')
        .fontSize(15)
        .fontColor(this.endTime.length > 0 ? UiStyle.TEXT_PRIMARY : '#B0B0B0')
        .layoutWeight(1)
      Text('选择').fontSize(14).fontColor(UiStyle.PRIMARY)
    }
    .width('100%')
    .height(46)
    .padding({ left: 12, right: 12 })
    .backgroundColor(UiStyle.GLASS_INPUT)
    .borderRadius(10)
    .border({ width: 1, color: '#66FFFFFF' })
    .onClick(() => {
      this.pickDateTime(false);
    })
  }

  @Builder
  walkOutRow() {
    Row() {
      Text('需要离校').fontSize(15).fontColor(UiStyle.TEXT_PRIMARY).layoutWeight(1)
      Toggle({ type: ToggleType.Switch, isOn: this.walkOut })
        .selectedColor(UiStyle.PRIMARY)
        .systemMaterial(new uiMaterial.ImmersiveMaterial({
          style: uiMaterial.ImmersiveStyle.ULTRA_THIN,
          interactive: true,
          lightEffect: { color: undefined }
        }))
        .onChange((value: boolean) => {
          this.onWalkOutChange(value);
        })
    }
    .width('100%')
    .height(48)
  }

  @Builder
  cityOutRow() {
    Row() {
      Text('需要出市').fontSize(15).fontColor(UiStyle.TEXT_PRIMARY).layoutWeight(1)
      Toggle({ type: ToggleType.Switch, isOn: this.cityOut })
        .selectedColor(UiStyle.PRIMARY)
        .systemMaterial(new uiMaterial.ImmersiveMaterial({
          style: uiMaterial.ImmersiveStyle.ULTRA_THIN,
          interactive: true,
          lightEffect: { color: undefined }
        }))
        .onChange((value: boolean) => {
          this.onCityOutChange(value);
        })
    }
    .width('100%')
    .height(48)
  }

  @Builder
  provinceOutRow() {
    Row() {
      Text('需要出省').fontSize(15).fontColor(UiStyle.TEXT_PRIMARY).layoutWeight(1)
      Toggle({ type: ToggleType.Switch, isOn: this.provinceOut })
        .selectedColor(UiStyle.PRIMARY)
        .systemMaterial(new uiMaterial.ImmersiveMaterial({
          style: uiMaterial.ImmersiveStyle.ULTRA_THIN,
          interactive: true,
          lightEffect: { color: undefined }
        }))
        .onChange((value: boolean) => {
          this.onProvinceOutChange(value);
        })
    }
    .width('100%')
    .height(48)
  }
}
