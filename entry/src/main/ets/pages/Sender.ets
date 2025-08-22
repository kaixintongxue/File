import { ApplicationTitle } from 'ohpm_king_custom_navtion'
import { closeClint, tpc_client } from '../utils/TcpClient';
import { router } from '@kit.ArkUI';
import { connection } from '@kit.NetworkKit';
import { scanBarcode, scanCore } from '@kit.ScanKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { connectionInfo } from '../viewmodels/FileModel'
import { PreferencesUtil } from '@pura/harmony-utils';

@Entry
@Component
struct Sender {
  @State message: string = '发送文件';
  @State titleTextAlign: TextAlign = TextAlign.Center
  @State isEdit: boolean = false
  @State hiddenBottomLine: boolean = false
  @State ipAddress: string = '';// 本地ip地址
  @State qrCodeData: string = '';// 二维码数据
  @State isServer: boolean = false;// 是否是服务端
  @State scanResult: string = '';// 扫描结果
  @State isConnected: boolean = false;// 是否连接

  async aboutToAppear(): Promise<void> {
    // 获取本机IP地址
    this.ipAddress = await this.getLocalIPAddress();
  }

  aboutToDisappear(): void {

  }

  // 获取本机IP地址
  async getLocalIPAddress(): Promise<string> {
    try {
      let netHandle = await connection.getDefaultNet();
      if (netHandle) {
        let connectionProperties : connection.ConnectionProperties = await connection.getConnectionProperties(netHandle);
        if (connectionProperties && connectionProperties.linkAddresses) {
          // let address : connection.NetAddress
          for (let address of connectionProperties.linkAddresses) {
            // 过滤IPv4地址
            if (address.address) {
              return address.address.address;
            }
          }
        }
      }
    } catch (error) {
      console.error('获取IP地址失败:', error);
    }
    return '';
  }
  // 启动扫码
  startScan() {
    let options: scanBarcode.ScanOptions = {
      scanTypes: [scanCore.ScanType.ALL],
      enableMultiMode: false,
      enableAlbum: true
    };

    scanBarcode.startScanForResult(getContext(), options)
      .then((result: scanBarcode.ScanResult) => {
        this.handleScanResult(result.originalValue);
      })
      .catch((error: BusinessError) => {
        console.error('扫码失败:', error);
      });
  }
  // 处理扫码结果
  handleScanResult(scanData: string) {
    try {
      const connectionInfo = JSON.parse(scanData) as connectionInfo;
      if (connectionInfo.type === 'tcp_connection') {
        tpc_client(connectionInfo.ip)
      }
    } catch (error) {
      console.error('解析二维码数据失败:', error);
    }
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

      Column({ space: 20 }) {
        // 客户端：扫描二维码
        Column({space:10}) {

          TextInput({placeholder:'请输入ip地址'})
            .onChange((value: string) => {
              this.ipAddress = value;
            })
            .width('60%')

          Button('扫描二维码连接')
            .onClick(() => {
              this.startScan()
            })

          Button('使用ip连接')
            .onClick(() => {
              tpc_client(this.ipAddress)
            })

          // Button('从相册选择二维码')
          //   .onClick(() => {
          //     // this.selectPhotoAndScan();
          //   })

          if (this.scanResult) {
            Text(`扫描结果: ${this.scanResult}`)
          }

          // 按钮使用
          Button('发送数据')
            .onClick(() => {
              router.pushUrl({
                url: 'pages/FileUpload'
              }).catch((err: Error) => {
                console.error('路由跳转失败:', JSON.stringify(err))
              })
            })

          Button('断开连接')
            .onClick(() => {
              closeClint() // 关闭客户端连接
              PreferencesUtil.putSync('isConnected', false)
            })
        }
      }
      .padding(20)
      .width('100%')
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}
