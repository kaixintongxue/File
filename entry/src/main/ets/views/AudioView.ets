import { abilityAccessCtrl, common } from '@kit.AbilityKit';
import { fileUri, picker } from '@kit.CoreFileKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { RouterUtils } from '../utils/RouterUtils';
import { PreferenceFlag } from '../utils/PreferenceCount';
import { ArrayUtil, PreferencesUtil } from '@q/harmony-utils';
import { media } from '@kit.MediaKit';
import { GetDocumentSize } from '../utils/GetDocumentSizeUtil';
import { AVPlayerUtil } from '../utils/AudioUtils';
import fs from '@ohos.file.fs';
interface FileInfo {
  name: string
  uri: string
  size: number
  type: string
}

/**
 * 访问器管理工具
 */

/**
 * 用户音频选择
 */
@Component
export struct AudioView {
  @State fileName: string[] = []
  @State audioUri: string[] = []
  @State isSheet: boolean = false
  @State currentTime: number = 0 //当前播放时间
  timeId: number = 0 //定时器
  audioPlayer: media.AudioPlayer | undefined

  // 动态获取权限
  async requestPermissions() {
    let atManager = abilityAccessCtrl.createAtManager();
    try {
      let result = await atManager.requestPermissionsFromUser(
        getContext(),
        ['ohos.permission.READ_MEDIA', 'ohos.permission.WRITE_MEDIA']
      );
      if (result.authResults[0] === 0) {
        console.info('权限申请成功');
      } else {
        console.error('权限申请被拒绝');
      }
    } catch (err) {
      console.error(`权限申请出错: ${err.code}, ${err.message}`);
    }
  }

  async aboutToAppear() {
    this.requestPermissions()
    if (ArrayUtil.isEmpty(this.fileName)) {
      this.fileName = await PreferencesUtil.get(PreferenceFlag.PREFERENCE_COUNT_AUDIO_NAME_ARRAY, []) as string[]
    }
    if (ArrayUtil.isEmpty(this.audioUri)) {
      this.audioUri = await PreferencesUtil.get(PreferenceFlag.PREFERENCE_COUNT_AUDIO_ARRAY, []) as string[]
    }
  }

  // 选择文件
  private async selectFiles() {
    try {
      let context = getContext(this) as common.Context; // 请确保 getContext(this) 返回结果为 UIAbilityContext
      let selectResult: picker.AudioSelectOptions = {
        maxSelectNumber: 5
      }
      const audioSelectOptions = new picker.AudioSelectOptions();
      let uri: string[] = [];
      let audioViewPicker = new picker.AudioViewPicker(context);
      audioViewPicker.select(audioSelectOptions).then((audioSelectResult: Array<string>) => {
        //文件选择成功后，返回被选中音频的uri结果集。
        uri = audioSelectResult;
        PreferencesUtil.put(PreferenceFlag.PREFERENCE_COUNT_AUDIO_ARRAY, uri)
        this.audioUri = uri
        let fileSizeArray = this.audioUri.map((item: string) => {
          return GetDocumentSize.getAudioSize(item);
        })
        let sum = fileSizeArray.reduce((accumulator, currentValue) => accumulator + currentValue, 0);
        PreferencesUtil.put(PreferenceFlag.GET_AUDIO_SIZE, sum)
        let result = uri.map((item) => {
          return this.getFileInfo(item)
        })
        this.fileName.push(...result)
        PreferencesUtil.put(PreferenceFlag.PREFERENCE_COUNT_AUDIO_NAME_ARRAY, this.fileName)
      }).catch((err: BusinessError) => {
      })
    } catch (err) {
      console.error('文件选择失败:', JSON.stringify(err))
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
  // 转换音频信息到沙箱
  saveToSandbox(fileUri: string):string{
  const context = getContext() as common.UIAbilityContext;
  const sandboxDir = context.filesDir; // 获取沙箱目录
  // 从file://URI中提取文件名
  const fileName = fileUri.substring(fileUri.lastIndexOf('/') + 1);
  const sandboxPath = `${sandboxDir}/${fileName}`;
  try {
    // 读取外部文件
    const file =  fs.openSync(fileUri, fs.OpenMode.READ_ONLY);
    const fileStat = fs.statSync(fileUri);
    const buffer = new ArrayBuffer(1024 * 1024); // 根据文件大小调整Buffer
      const fileContent =  fs.readSync(file.fd,buffer);
    // 写入沙箱文件
    const sandboxFile =  fs.openSync(sandboxPath, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE);
     fs.writeSync(sandboxFile.fd, buffer);
    // 关闭文件描述符
     fs.closeSync(file.fd);
     fs.closeSync(sandboxFile.fd);
    AVPlayerUtil.playAvPlayerWithCallback(sandboxPath, {}, false)
    return sandboxPath;
  } catch (error) {
    const err = error as BusinessError;
    console.error(`文件操作失败: ${err.code}, ${err.message}`);
    return '错误信息'
  }
}
  async  fileUriToFd(fileUri: string): Promise<string> {
  try {
    // 去除 `file://` 前缀，获取实际路径
    const filePath = fileUri.replace('file://', '');
    // 以只读模式打开文件
    const fileData='fd://'+filePath
    return fileData; // 返回文件描述符
  } catch (error) {
    console.error(`文件打开失败: ${error.message}`);
    return '2'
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
        Text('音频')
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
  NoAudio() {
    Column({ space: 40 }) {
      Image($r('app.media.add'))
        .width(70)
        .fillColor('#e7e7e7')
      Text('点击添加视频')
        .fontColor('#e8e8e8')
    }
    .onClick(() => {
      //   todo 拉起本地上册并添加图片
      this.selectFiles()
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
  AudioList() {
    Column({ space: 20 }) {
      ForEach(this.audioUri, (item: string, index: number) => {
        Row({ space: 5 }) {
          Image($r('app.media.audio'))
            .width(30)
            .margin({ left: 10 })
          Text(this.fileName[index].replace(/%/g, ' '))
        }
        .onClick(async () => {
          // this.saveToSandbox(item)
          // let fileUriObject = new fileUri.FileUri(item);
          // let sandboxPath = fileUriObject.path;
          //
          const fd = await this.fileUriToFd(item);
          AVPlayerUtil.playAvPlayerWithCallback(fd, {}, false)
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
      Text('添加音频')
        .onClick(() => {
          this.selectFiles()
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
      if (this.audioUri.length === 0) {
        this.NoAudio()
      } else {
        this.AudioList()
      }
    }
    .bindSheet(this.isSheet, this.bindBuilder(),
      { height: 100, width: '100%', showClose: false })
    .height('100%')
    .width('100%')
    .backgroundColor('#f7f7f7')
  }
}
