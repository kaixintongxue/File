import socket from '@ohos.net.socket';
import { BusinessError } from '@ohos.base';
import { promptAction } from '@kit.ArkUI';
import { StrUtil } from '@pura/harmony-utils'
import { fileReceiver } from './FileReceiverUtil';

const tcpServer = socket.constructTCPSocketServerInstance();
let tcpConnectArray: socket.TCPSocketConnection[] = []; //

// 创建tcp server （接收端）
export function create_server(ip:string,callback:()=>void): void {

  let ipAddress : socket.NetAddress = {} as socket.NetAddress;
  ipAddress.address = ip;// 绑定所有网络接口
  ipAddress.port = 4651;

  // 可以自动分配端口
  tcpServer.listen(ipAddress, (err: BusinessError) => {
    if (err) {
      console.log("listen fail");
      return;
    }
    console.log("listen success");
    promptAction.showToast({
      message: JSON.stringify('listen success'),
      duration: 2000
    });
  });

  class SocketInfo {
    message: ArrayBuffer = new ArrayBuffer(1);
    remoteInfo: socket.SocketRemoteInfo = {} as socket.SocketRemoteInfo;
  }

  tcpServer.on("connect", (client: socket.TCPSocketConnection) => {
    tcpConnectArray.push(client);
    console.warn('fxm debug : client connect.', client.clientId)

    callback();

    client.on("close", () => {
      console.log("on close success");
    });

    // 启用消息缓冲区处理
    const messageBuffer = new MessageBuffer();

    client.on("message", (value: SocketInfo) => {
      let msg = StrUtil.bufferToStr(value.message)
      const messages = messageBuffer.addData(msg as string);
      // 处理每个完整的消息
      messages.forEach(message => {
        try {
          fileReceiver.handleFileMessage(message);
          console.log("处理消息成功:", message.substring(0, 100) + "...");
        } catch (error) {
          console.error('处理单个消息失败:', error);
        }
      });

      console.log("接收到数据长度:", msg.length);
      console.warn('fxm debug : received message = ', msg.substring(0, 200) + "...");

    })
  })
}

class MessageBuffer {
  private buffer: string = '';

  addData(data: string): string[] {
    this.buffer += data;
    const messages: string[] = [];

    // 查找完整的JSON消息
    let braceCount = 0;
    let start = 0;
    let inString = false;
    let escapeNext = false;

    for (let i = 0; i < this.buffer.length; i++) {
      const char = this.buffer[i];

      if (escapeNext) {
        escapeNext = false;
        continue;
      }

      if (char === '\\') {
        escapeNext = true;
        continue;
      }

      if (char === '"' && !escapeNext) {
        inString = !inString;
        continue;
      }

      if (!inString) {
        if (char === '{') {
          if (braceCount === 0) {
            start = i; // 记录消息开始位置
          }
          braceCount++;
        } else if (char === '}') {
          braceCount--;
          if (braceCount === 0) {
            // 找到完整消息
            const message = this.buffer.substring(start, i + 1);
            messages.push(message);
          }
        }
      }
    }

    // 保留未完成的消息
    if (braceCount > 0 && start < this.buffer.length) {
      this.buffer = this.buffer.substring(start);
    } else {
      this.buffer = '';
    }

    return messages;
  }
}
