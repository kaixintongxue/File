import { PreferencesUtil } from '@pura/harmony-utils'
import { ApplicationTitle } from 'ohpm_king_custom_navtion';
import { FileInfo } from '../viewmodels/FileModel'
import { router } from '@kit.ArkUI';
import { FileReceiver } from '../utils/FileReceiverUtil';

@Entry
@Component
struct FileList {
  @State fileList : FileInfo[] = PreferencesUtil.getSync('fileInfo',[]) as  FileInfo[]
  @State message: string = '接收文件列表';
  @State titleTextAlign: TextAlign = TextAlign.Center
  @State isEdit: boolean = false
  @State hiddenBottomLine: boolean = false

  aboutToAppear(): void {

  }

  build() {
    Column(){
      ApplicationTitle({
        tStateHeight:0,
        tHeight:60,
        hiddenBottomLine:this.hiddenBottomLine,
        bottomLineColor: '#f5f5f5',
        tBgColor:'#fff',
        title: this.message,
        titleTextAlign:this.titleTextAlign,
        titleOverflow:TextOverflow.Ellipsis,
        backAction:()=>{
          router.back()
        }
      })

      Column(){
        Text('接收文件列表:')
      }

      ForEach(this.fileList,(fileInfo:FileInfo,index:number)=>{
        Row(){
          Text(fileInfo.name)
        }
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)
        .width('100%')
        .height(30)
        .padding(10)
      })
    }
    .width('100%')
    .height('100%')
  }
}