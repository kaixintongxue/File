import { create_server } from '../utils/TcpServer';
import { connection } from '@kit.NetworkKit';
import { connectionInfo } from '../viewmodels/FileModel'
import { ApplicationTitle } from 'ohpm_king_custom_navtion'
import { router } from '@kit.ArkUI';
import { PreferencesUtil } from '@pura/harmony-utils';

@Entry
@Component
struct Receiver {
  @State ipAddress: string = '';// 本地ip地址
  @State qrCodeData: string = '';// 二维码数据
  @State isServer: boolean = false;// 是否是服务端
  @State scanResult: string = '';// 扫描结果
  @Watch('goPage')
  @State isConnected: boolean = PreferencesUtil.getSync('isConnected', false) as boolean;// 是否连接

  @State message: string = '接收文件';
  @State titleTextAlign: TextAlign = TextAlign.Center
  @State isEdit: boolean = false
  @State hiddenBottomLine: boolean = false

  async aboutToAppear(): Promise<void> {
    this.ipAddress = await this.getLocalIPAddress();// 获取本机IP地址
    this.generateQRCodeData() // 生成二维码数据

    if(!this.isConnected){
      create_server(this.ipAddress,()=>{
        this.isConnected = true;
        PreferencesUtil.putSync('isConnected', true)
      });
    }
  }

  goPage(){
    if (this.isConnected) {
        router.pushUrl({
          url: 'pages/FileList'
        })
    }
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

  // 生成包含IP和端口的二维码数据
  generateQRCodeData() {
    const connectionInfo = {
      ip: this.ipAddress,
      port: 4651,
      type: 'tcp_connection'
    } as connectionInfo;
    this.qrCodeData = JSON.stringify(connectionInfo);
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
        // 服务端：显示二维码
        Column({space:10}) {
          Text(`本机IP: ${this.ipAddress}`)
          Text('请对方扫描此二维码连接：')
          QRCode(this.qrCodeData)
            .color(Color.Black)
            .backgroundColor(Color.White)
            .width(200)
            .height(200)

          // Button('启动服务器')
          //   .onClick(() => {
          //     create_server(this.ipAddress);
          //   })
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