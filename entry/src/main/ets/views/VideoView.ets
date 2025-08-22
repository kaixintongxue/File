import { RouterUtils } from '../utils/RouterUtils';
import { BusinessError } from '@kit.BasicServicesKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { router } from '@kit.ArkUI';
import { ArrayUtil, PreferencesUtil } from '@q/harmony-utils';
import { PreferenceFlag } from '../utils/PreferenceCount';
import { GetDocumentSize } from '../utils/GetDocumentSizeUtil';
import { CustomDialogExampleTwo } from '../components/Dialog';

export interface photoInfo {
  img: string
}

export interface uriData {
  url: string
}

@Component
export struct VideoView {
  @State videoList: string[] = [];
  @State fileName: string[] = []
  @State isSheet: boolean = false
  @State centerIndex: number = 0; // 当前居中视频索引（用于自动播放逻辑）
  @State videoIndex: number = -1
  dialogController: CustomDialogController = new CustomDialogController({
    builder: CustomDialogExampleTwo({
      confirm: () => {
        this.videoList = this.videoList.filter((item: string, index: number) => {
          return index !== this.videoIndex
        })
        let fileSizeArray = this.videoList.map((item: string) => {
          return GetDocumentSize.getImageSize(item);
        })
        let sum = fileSizeArray.reduce((accumulator, currentValue) => accumulator + currentValue, 0);
        PreferencesUtil.put(PreferenceFlag.GET_PHOTO_SIZE, sum)
        PreferencesUtil.put(PreferenceFlag.PREFERENCE_COUNT_IMAGE_ARRAY, this.videoList)
      },
      title: '视频'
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

  async aboutToAppear() {
    if (ArrayUtil.isEmpty(this.fileName)) {
      this.fileName = await PreferencesUtil.get(PreferenceFlag.PREFERENCE_COUNT_VIDEO_NAME_ARRAY, []) as string[]
    }
    if (ArrayUtil.isEmpty(this.videoList)) {
      this.videoList = await PreferencesUtil.get(PreferenceFlag.PREFERENCE_COUNT_VIDEO_ARRAY, []) as string[]
    }
  }

  // 选择视频文件
  async example() {
    try {
      let recommendOptions: photoAccessHelper.RecommendationOptions = {
        recommendationType: photoAccessHelper.RecommendationType.ID_CARD
      }
      let options: photoAccessHelper.PhotoSelectOptions = {
        MIMEType: photoAccessHelper.PhotoViewMIMETypes.VIDEO_TYPE,
        maxSelectNumber: 1,
        recommendationOptions: recommendOptions
      }
      let photoPicker = new photoAccessHelper.PhotoViewPicker();
      photoPicker.select(options).then((PhotoSelectResult: photoAccessHelper.PhotoSelectResult) => {
        this.videoList = PhotoSelectResult.photoUris
        let fileSizeArray = this.videoList.map((item: string) => {
          return GetDocumentSize.getVideoSize(item);
        })
        let sum = fileSizeArray.reduce((accumulator, currentValue) => accumulator + currentValue, 0);
        PreferencesUtil.put(PreferenceFlag.GET_VIDEO_SIZE, sum)
        PreferencesUtil.put(PreferenceFlag.PREFERENCE_COUNT_VIDEO_ARRAY, this.videoList)
        let result = this.videoList.map((item) => {
          return this.getFileInfo(item)
        })
        this.fileName.push(...result)
        PreferencesUtil.put(PreferenceFlag.PREFERENCE_COUNT_VIDEO_NAME_ARRAY, this.fileName)
      }).catch((err: BusinessError) => {
        console.error(`PhotoViewPicker.select failed with err: ${err.code}, ${err.message}`);
      });
    } catch (error) {
      let err: BusinessError = error as BusinessError;
      console.error(`PhotoViewPicker failed with err: ${err.code}, ${err.message}`);
    }
  }

  // 获取文件信息
  getFileInfo(uri: string): string {
    try {
      // 从URI中提取文件名
      const fileName = uri.substring(uri.lastIndexOf('/') + 1) || '未知文件'
      return fileName
    } catch (err) {
      console.error('获取文件信息失败:', JSON.stringify(err))
      return '错误文件'
    }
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
        Text('视频')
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
  NoVideo() {
    Column({ space: 40 }) {
      Image($r('app.media.add'))
        .width(70)
        .fillColor('#e7e7e7')
      Text('点击添加视频')
        .fontColor('#e8e8e8')

    }
    .onClick(() => {
      //   todo 拉起本地上册并添加图片
      this.example()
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
    Column({ space: 20 }) {
      ForEach(this.videoList, (item: string, index: number) => {
        Row({ space: 5 }) {
          Image($r('app.media.Video'))
            .width(30)
            .margin({ left: 10 })
          Text(this.fileName[index].replace(/%/g, ' '))
        }
        .gesture(
          // 绑定可以重复触发的LongPressGesture
          LongPressGesture()
            .onAction(() => {
              this.videoIndex = index
              this.dialogController.open()
            })
        )
        .onClick(() => {
          let param = { url: item } as uriData
          router.pushUrl({ url: 'pages/PlayVideoPage', params: param })
        })
        .width('98%')
        .height(50)
        .margin({ top: 10 })
        .backgroundColor(Color.White)
        .borderRadius(10)
      })
    }
    .height('100%')
    .width('100%')
  }

  /**
   * 半模态弹窗
   */
  @Builder
  bindBuilder() {
    Column({ space: 20 }) {
      Text('添加视频')
        .onClick(() => {
          this.example()
          this.isSheet = false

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
      if (this.videoList.length === 0) {
        this.NoVideo()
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