import socket from '@ohos.net.socket';
import { BusinessError } from '@ohos.base';
import { promptAction } from '@kit.ArkUI';
import { FileTransferProtocol } from '../viewmodels/FileModel';
import { util } from '@kit.ArkTS';

export const tcp = socket.constructTCPSocketInstance();

// 创建TCP客户端（发送端）
export function tpc_client(serverIP: string): void {
  class SocketInfo {
    message: ArrayBuffer = new ArrayBuffer(1);
    remoteInfo: socket.SocketRemoteInfo = {} as socket.SocketRemoteInfo;
  }

  // 订阅UDPSocket连接的接收消息事件。使用callback方式作为异步方法。
  tcp.on('message', (value: SocketInfo) => {
    console.log("on message");
    let buffer = value.message;
    let dataView = new DataView(buffer);
    let str = "";
    for (let i = 0; i < dataView.byteLength; ++i) {
      str += String.fromCharCode(dataView.getUint8(i));
    }
    console.log("on connect received:" + str);
    promptAction.showToast({
      message: JSON.stringify(str),
      duration: 2000
    });
  });
  // 订阅UDPSocket连接的连接事件。使用callback方式作为异步方法。
  tcp.on('connect', () => {
    AlertDialog.show({
      message: "已连接"
    })
    console.log("on connect");
  });
  //订阅TCPSocket的连接事件或关闭事件。使用callback方式作为异步方法。
  tcp.on('close', () => {
    AlertDialog.show({
      message: "已关闭连接"
    })
    console.log("on close");
  });

  // 绑定本地IP地址和端口号。
  let ipAddress: socket.NetAddress = {} as socket.NetAddress;

  // 设置与指定 IP 地址和端口号的连接。
  ipAddress.address = serverIP;
  ipAddress.port = 4651;

  // 设置TCP连接参数。
  let tcpConnect: socket.TCPConnectOptions = {} as socket.TCPConnectOptions;
  tcpConnect.address = ipAddress; // 设置连接的IP地址和端口号
  tcpConnect.timeout = 20000; // 设置连接超时时间

  // 创建TCP连接
  tcp.connect(tcpConnect, (err: BusinessError) => {
    if (err) {
      console.log('connect fail' + JSON.stringify(err));
      return;
    }
    AlertDialog.show({
      message: "连接成功"
    })
    console.log('connect success');
  });
};

let clientSendOptions: socket.TCPSendOptions = {} as socket.TCPSendOptions;// TCPSocket发送请求的参数。

// ArrayBuffer转Base64（鸿蒙版本）
function arrayBufferToBase64(buffer: ArrayBuffer): string {
  const uint8Array = new Uint8Array(buffer);
  const helper = new util.Base64Helper();
  return helper.encodeToStringSync(uint8Array);
}

// 发送消息
export function sendMsg(protocol: FileTransferProtocol|string) : Promise<void> {
  return new Promise((resolve, reject) => {
    let data: string;
    if (typeof protocol === 'string') {
      data = protocol;
    } else {
      // 处理ArrayBuffer序列化
      const serializable = {
        type:protocol.type,
        fileName: protocol.fileName,
        fileSize: protocol.fileSize,
        fileType: protocol.fileType,
        chunkIndex: protocol.chunkIndex,
        totalChunks: protocol.totalChunks,
        chunkSize: protocol.chunkSize,
        chunkData: protocol.chunkData,
        checksum: protocol.checksum,
        isBase64: false
      } as FileTransferProtocol;
      if (protocol.chunkData) {
        serializable.chunkData = arrayBufferToBase64(protocol.chunkData as ArrayBuffer);
        serializable.isBase64 = true;
      }
      data = JSON.stringify(serializable);
    }

    clientSendOptions.data = data;

    tcp.send(clientSendOptions, (err: BusinessError) => {
      if (err) {
        reject(err);
      } else {
        resolve();
      }
    });
  });

};

// 断开连接
export function closeClint() {
  tcp.close();// 关闭TCP连接
  AlertDialog.show({
    message: "已断开连接"
  })
}