import media from '@ohos.multimedia.media';
import common from '@ohos.app.ability.common';
import fs from '@ohos.file.fs';
import { BusinessError } from '@kit.BasicServicesKit';

@Entry
@Component
struct AudioPlayerDemo {
  private avPlayer: media.AVPlayer | null = null;
  @State isPlaying: boolean = false;
  @State currentPos: number = 0;
  @State duration: number = 0;
  @State timerId: number = -1
  // 初始化播放器
  async initPlayer(fileUri: string) {
    try {
      // 1. 创建实例
      this.avPlayer = await media.createAVPlayer();
      // 2. 转换file://路径为fd格式
      const fdUrl = await this.convertToFd(fileUri);
      this.avPlayer.fdSrc = fdUrl;
      // 3. 设置回调监听
      this.setupCallbacks();
    } catch (err) {
      console.error(`初始化失败: ${(err as BusinessError).message}`);
    }
  }
  // 转换file://路径为fd描述符
  private async convertToFd(fileUri: string): Promise<media.AVFileDescriptor> {
    const context = getContext(this) as common.UIAbilityContext;
    const sandboxPath = fileUri.replace('file://', ''); // 去除协议头
    const file = await fs.open(sandboxPath, fs.OpenMode.READ_ONLY);
    const fileStat = fs.statSync(sandboxPath);
    return { fd: file.fd, offset: 0, length: fileStat.size };
  }
  // 设置事件监听
  private setupCallbacks() {
    if (!this.avPlayer) {
      return;
    }
    // 状态变化监听
    this.avPlayer.on('stateChange', (state: string) => {
      switch (state) {
        case 'initialized':
          this.avPlayer!.prepare();
          break;
        case 'prepared':
          this.duration = this.avPlayer?.duration as number
          break;
        case 'playing':
          this.isPlaying = true;
          this.startProgressTimer();
          break;
        case 'paused':
          this.isPlaying = false;
          this.stopProgressTimer();
          break;
      }
    });

    // 错误处理
    this.avPlayer.on('error', (err: BusinessError) => {
      console.error(`播放错误: ${err.code}-${err.message}`);
      this.releasePlayer();
    });
  }
  // 启动进度定时器
  private startProgressTimer() {
    this.stopProgressTimer();
    this.timerId = setInterval(() => {
      this.currentPos = this.avPlayer?.currentTime as number
    }, 500);
  }
  // 停止进度定时器
  private stopProgressTimer() {
    clearInterval(this.timerId);
  }
  // 控制方法
  playPause() {
    if (this.isPlaying) {
      this.avPlayer?.pause();
    } else {
      this.avPlayer?.play();
    }
  }
  // 释放资源
  releasePlayer() {
    this.stopProgressTimer();
    this.avPlayer?.release();
    this.avPlayer = null;
  }
  // 页面生命周期
  aboutToAppear() {
    this.initPlayer('file:///data/storage/el2/base/files/audio.mp3'); // 替换为实际路径
  }

  aboutToDisappear() {
    this.releasePlayer();
  }

  // UI布局
  build() {
    Column() {
      Row({ space: 20 }) {
        Button(this.isPlaying ? '暂停' : '播放')
          .onClick(() => this.playPause())
        Button('停止')
          .onClick(() => {
            this.avPlayer?.stop();
            this.currentPos = 0;
          })
      }
    }
    .padding(100)
  }
}