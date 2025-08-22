import { tpc_client } from '../utils/TcpClient';
import { create_server } from '../utils/TcpServer';
import { wifiManager } from '@kit.ConnectivityKit';
import { router } from '@kit.ArkUI';
import { connection } from '@kit.NetworkKit';
import { scanBarcode, scanCore } from '@kit.ScanKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { connectionInfo } from '../viewmodels/FileModel'
import { PreferencesUtil } from '@pura/harmony-utils';


@Entry
@Component
struct Index {
  @State peerDevices: wifiManager.WifiP2pDevice[] = []// p2p设备列表
  @State p2pLinkInfo?:wifiManager.WifiP2pLinkedInfo = undefined
  @State ipAddress: string = '';// 本地ip地址
  @State qrCodeData: string = '';// 二维码数据
  @State isServer: boolean = false;// 是否是服务端
  @State scanResult: string = '';// 扫描结果
  @State isConnected: boolean = PreferencesUtil.getSync('isConnected', false) as boolean;// 是否连接

  async aboutToAppear(): Promise<void> {
    // 获取本机IP地址
    this.ipAddress = await this.getLocalIPAddress();

    this.generateQRCodeData() // 生成二维码数据
  }

  onPageShow(): void {
    this.isConnected = PreferencesUtil.getSync('isConnected', false) as boolean;
  }

  aboutToDisappear(): void {
    PreferencesUtil.putSync('isConnected', false)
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

  // 传输页
  @Builder
  Transmission(){
    Column({space:20}){
      Button('接收端')
        .onClick(()=>{
          if(this.isConnected){
            router.pushUrl({
              url: 'pages/FileList'
            })
          }else {
            // 跳转到接收端页面  Receiver
            router.pushUrl({
              url: 'pages/Receiver'
            })
          }
        })
      Button('发送端')
        .onClick(()=>{
          // 跳转到发送端页面  Sender
          router.pushUrl({
            url: 'pages/Sender'
          })
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  // 传输记录
  @Builder
  TransmissionRecord(){
    Column(){
      Text('这是传输记录页面')
    }
  }

  build() {
    Column(){
      Tabs({barPosition:BarPosition.End}) {
        TabContent(){
          this.Transmission()
        }
        .tabBar('传输')
        TabContent(){
          this.TransmissionRecord()
        }
        .tabBar('传输记录')
      }
    }
    .width('100%')
    .height('100%')

  }

}