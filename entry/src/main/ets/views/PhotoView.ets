import { abilityAccessCtrl, common } from '@kit.AbilityKit';
import { picker } from '@kit.CoreFileKit';
import { PreferencesUtil } from '@q/harmony-utils';
import { GetDocumentSize } from '../utils/GetDocumentSizeUtil';
import { PreferenceFlag } from '../utils/PreferenceCount';
import { RouterUtils } from '../utils/RouterUtils';
import promptAction from '@ohos.promptAction';
import { CustomDialogExampleTwo } from '../components/Dialog';
export interface photoInfo {
  img: string
}
@Component
export struct PhotoView {
  @State imgList: string[] = [];
  @Prop photoList: string[];
  @State isSheet: boolean = false
  @State imageIndex: number = -1
  dialogController: CustomDialogController = new CustomDialogController({
    builder: CustomDialogExampleTwo({
      confirm: () => {
        this.imgList = this.imgList.filter((item: string, index: number) => {
          return index !== this.imageIndex
        })
        let fileSizeArray = this.imgList.map((item: string) => {
          return GetDocumentSize.getImageSize(item);
        })
        let sum = fileSizeArray.reduce((accumulator, currentValue) => accumulator + currentValue, 0);
        PreferencesUtil.put(PreferenceFlag.GET_PHOTO_SIZE, sum)
        PreferencesUtil.put(PreferenceFlag.PREFERENCE_COUNT_IMAGE_ARRAY, this.imgList)
      },
      title: '图片'
    }),
    autoCancel: true,
    onWillDismiss: (dismissDialogAction: DismissDialogAction) => {
      console.info(`reason= ${dismissDialogAction.reason}`);
      console.info('dialog onWillDismiss');
      if (dismissDialogAction.reason == DismissReason.PRESS_BACK) {
        dismissDialogAction.dismiss();
      }
      if (dismissDialogAction.reason == DismissReason.TOUCH_OUTSIDE) {
        dismissDialogAction.dismiss();
      }
    },
    alignment: DialogAlignment.Center,
    gridCount: 4,
    customStyle: false,
    cornerRadius: 10,
    height: 150,
  })
  /**
   * 动态获取权限
   */
  async requestPermission() {
    const atManager = abilityAccessCtrl.createAtManager();
    const context = getContext(this) as common.UIAbilityContext;
    const grantStatus = await atManager.requestPermissionsFromUser(context, ['ohos.permission.READ_IMAGEVIDEO']);
    if (grantStatus.authResults[0] === 0) {
      console.log('权限已授权');
    }
  }
  /**
   * 选择图片并保存图片数组
   */
  async selectImages() {
    try {
      const options = new picker.PhotoSelectOptions();
      options.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE; // 仅选择图片
      options.maxSelectNumber = 9; // 最多选择9张
      const photoPicker = new picker.PhotoViewPicker();
      const result = await photoPicker.select(options);
      this.imgList = result.photoUris; // 获取图片URI数组
      let fileSizeArray = this.imgList.map((item: string) => {
        return GetDocumentSize.getImageSize(item);
      })
      let sum = fileSizeArray.reduce((accumulator, currentValue) => accumulator + currentValue, 0);
      PreferencesUtil.put(PreferenceFlag.GET_PHOTO_SIZE, sum)
      PreferencesUtil.put(PreferenceFlag.PREFERENCE_COUNT_IMAGE_ARRAY, this.imgList)
    } catch (err) {
      console.error(`选择图片失败: ${err.code}, ${err.message}`);
    }
  }
  async deleteImage() {
    // 1. 选择图片
    const photoSelectOptions = new picker.PhotoSelectOptions();
    photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
    photoSelectOptions.maxSelectNumber = 1;
    const photoPicker = new picker.PhotoViewPicker();
    const result = await photoPicker.select(photoSelectOptions);
    const photoUri = result.photoUris[0];
    // 2. 获取文件大小
    const fileSize = await GetDocumentSize.getImageSize(photoUri);
    promptAction.showToast({ message: `图片大小: ${String(fileSize / 1000 / 1000).replace(/(\.\d{2})\d*/, "$1")} MB` })
    console.log(`图片大小: ${fileSize} MB`);
  }
  async aboutToAppear() {
    // 页面加载时获取首选项里面的图片
    const result = await PreferencesUtil.get(PreferenceFlag.PREFERENCE_COUNT_IMAGE_ARRAY, []) as string[]
    this.imgList = result
  }
  /**
   * 标题
   */
  @Builder
  titleBuilder() {
    Column() {
      Row() {
        Image($r('app.media.back'))
          .margin({ left: 15 })
          .width(20)
          .onClick(() => {
            RouterUtils.routerBack()
          })
        Text('图片')
          .onClick(() => {
            this.deleteImage()
          })
        Text('编辑').margin({ right: 15 })
          .onClick(() => {
            this.isSheet = true
          })
      }
      .margin({ top: 45 })
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .backgroundColor(Color.White)
    .height(100)
    .width('100%')
  }
  /**
   * 无图片是显示的页面
   */
  @Builder
  NoPhoto() {
    Column({ space: 40 }) {
      Image($r('app.media.add'))
        .width(70)
        .fillColor('#e7e7e7')
      Text('点击添加图片')
        .fontColor('#e8e8e8')
    }
    .onClick(() => {
      //   todo 拉起本地上册并添加图片
      this.requestPermission()
      this.selectImages()
    })
    .border({ width: 1, color: '#e7e7e7', style: BorderStyle.Dashed })
    .width(280)
    .height(200)
    .margin({ top: 200 })
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }
  /**
   * 图片列表
   */
  @Builder
  PhotoList() {
    Grid() {
      ForEach(this.imgList, (item: string, index: number) => {
        GridItem() {
          Image(item)
            .width(100)
            .height(100)
            .draggable(false)
            .borderRadius(10)
            .gesture(
              // 绑定可以重复触发的LongPressGesture
              LongPressGesture()
                .onAction(() => {
                  this.imageIndex = index
                  console.info('imageIndex', this.imageIndex)
                  this.dialogController.open()
                })
            )
            .onClick(() => {
              let photoObj = {
                img: item
              } as photoInfo
              RouterUtils.routerPush('PhotoPreviewPage', photoObj)
            })
        }
      })
    }
    .columnsTemplate('1fr 1fr 1fr')
    .rowsGap(10)
    .columnsGap(10)
    .height(280)
    .margin({ top: 20 })
  }
  /**
   * 半模态弹窗
   */
  @Builder
  bindBuilder() {
    Column({ space: 20 }) {
      Text('添加图片')
        .onClick(() => {
          this.isSheet = false
          this.requestPermission()
          this.selectImages()
        })
      Text('取消')
        .onClick(() => {
          this.isSheet = false
        })

    }
    .width('100%')
    .height(100)
  }
  build() {
    Column() {
      /**
       * 导航栏
       */
      this.titleBuilder()
      if (this.imgList.length === 0) {
        this.NoPhoto()
      } else {
        this.PhotoList()
      }
    }
    .bindSheet(this.isSheet, this.bindBuilder(),
      { height: 100, width: '100%', showClose: false })
    .height('100%')
    .width('100%')
    .backgroundColor('#f7f7f7')
  }
}