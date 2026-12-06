import { SongItemType, PlayState } from '../models';
import animator from '@ohos.animator';
import { AnimatorResult } from '@ohos.animator';
import router from '@ohos.router';
import { AVPlayerManager, SONG_KEY } from '../utils/AVPlayerManager';
interface RouterParams {
  song: SongItemType;
  playList?: SongItemType[];
}
@Entry
@Component
struct Play {
  @State panelHeight: string = '0%';
  @StorageLink(SONG_KEY) @Watch('changeAnimate')
  playState: PlayState = new PlayState();
  @State rotateAngle: number = 0;
  animatorResult: AnimatorResult = animator.create({
    duration: 1000 * 15,
    easing: 'linear',
    delay: 0,
    fill: 'none',
    direction: 'normal',
    iterations: -1,
    begin: 0,
    end: 360
  });
  @Builder
  deleteButton(index: number) {
    Button('删除')
      .backgroundColor('#ff3c3c3c')
      .fontColor(Color.White)
      .width(80)
      .height('100%')
      .type(ButtonType.Normal)
      .onClick(async () => {
        if (this.playState.playList.length <= 1) {
          this.playState.playList = [];
          this.playState.playIndex = 0;
          AppStorage.setOrCreate(SONG_KEY, JSON.parse(JSON.stringify(this.playState)));
          await AVPlayerManager.pause();
          return;
        }
        this.playState.playList.splice(index, 1);
        if (this.playState.playIndex === index) {
          if (this.playState.playIndex >= this.playState.playList.length) {
            this.playState.playIndex = this.playState.playList.length - 1;
          }
          AppStorage.setOrCreate(SONG_KEY, JSON.parse(JSON.stringify(this.playState)));
          await AVPlayerManager.singPlay(this.playState.playList[this.playState.playIndex]);
        }
        else if (index < this.playState.playIndex) {
          this.playState.playIndex -= 1;
          AppStorage.setOrCreate(SONG_KEY, JSON.parse(JSON.stringify(this.playState)));
        }
        else {
          AppStorage.setOrCreate(SONG_KEY, JSON.parse(JSON.stringify(this.playState)));
        }
      })
  }
  async aboutToAppear() {
    await AVPlayerManager.init();
    const params = router.getParams() as RouterParams;
    if (params && params.song) {
      await AVPlayerManager.singPlay(params.song, params.playList, params.playList?.findIndex(item => item.id === params.song.id));
    }
    this.animatorResult.onFrame = (val: number) => {
      this.rotateAngle = val;
    };
  }
  changeAnimate() {
    if (this.playState.isPlay) {
      this.animatorResult.play();
    } else {
      this.animatorResult.pause();
    }
  }
  number2time(number: number) {
    if (number >= 60 * 1000) {
      const s = Math.ceil(number / 1000 % 60);
      const m = Math.floor(number / 1000 / 60);
      const second = s.toString().padStart(2, '0');
      const minute = m.toString().padStart(2, '0');
      return minute + ':' + second;
    } else {
      const s = Math.ceil(number / 1000 % 60);
      const second = s.toString().padStart(2, '0');
      return '00:' + second;
    }
  }
  build() {
    Column() {
      Stack({ alignContent: Alignment.Bottom }) {
        Image(this.playState.img)
          .width('100%')
          .height('100%')
          .blur(1000)
          .objectFit(ImageFit.Cover)
        Column() {
          Row()
            .width('100%')
            .height(80)
            .backgroundColor(Color.Transparent)
          Stack({ alignContent: Alignment.Top }) {
            Stack() {
              Image(this.playState.img)
                .width('65%')
                .height('65%')
                .borderRadius(400)
                .clip(true)
                .objectFit(ImageFit.Cover)
            }
            .width('100%')
            .aspectRatio(1)
            .backgroundImage($r('app.media.ic_cd'))
            .backgroundImageSize({ width: '100%', height: '100%' })
            .rotate({ angle: this.playState.isPlay ? this.rotateAngle : 0 })
            .alignSelf(ItemAlign.Center)
            .clip(true)
            Image($r('app.media.ic_stylus'))
              .width(200)
              .aspectRatio(1)
              .position({ x: 30, y: -70 })
              .rotate({
                angle: this.playState.isPlay ? -40 : -60,
                centerX: 100,
                centerY: 30
              })
              .animation({ duration: 500 })
          }
          .width('75%')
          .aspectRatio(1)
          .margin({ top: 45 })
          .clip(false)
          .backgroundColor(Color.Transparent)
          Column({ space: 8 }) {
            Text(this.playState.title)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text(this.playState.artist)
              .fontSize(18)
              .fontColor(Color.White)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .margin({ top: 70, bottom: 60 })
          Row() {
            Badge({ value: '99+', style: { badgeSize: 12, badgeColor: '#45CCCCCC', borderWidth: 0 } }) {
              Image($r('app.media.ic_like'))
                .fillColor(Color.White)
                .width(24)
            }
            Badge({ value: '10W', style: { badgeSize: 12, badgeColor: '#45CCCCCC', borderWidth: 0 } }) {
              Image($r('app.media.ic_comment_o'))
                .fillColor(Color.White)
                .width(24)
            }
            Badge({ value: 'hot', style: { badgeSize: 12, badgeColor: '#a8ff3131', borderWidth: 0 } }) {
              Image($r('app.media.ic_bells_o'))
                .fillColor(Color.White)
                .width(24)
            }
            Badge({ value: 'vip', style: { badgeSize: 12, badgeColor: '#b7efd371', borderWidth: 0 } }) {
              Image($r('app.media.ic_download_o'))
                .fillColor(Color.White)
                .width(24)
            }
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
          .margin({ bottom: 20 })
          .clip(true)
          Row({ space: 8 }) {
            Text(this.number2time(this.playState.time))
              .fontSize(12)
              .fontColor(Color.White)
            Slider({
              value: this.playState.time,
              min: 0,
              max: this.playState.duration
            })
              .layoutWeight(1)
              .blockColor(Color.White)
              .selectedColor(Color.White)
              .trackColor('#ccc5c5c5')
              .trackThickness(2)
              .onChange((value: number) => {
                AVPlayerManager.seek(value);
              })
            Text(this.number2time(this.playState.duration))
              .fontSize(12)
              .fontColor(Color.White)
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 24 })
          Row() {
            if (this.playState.playMode == 'auto') {
              Image($r('app.media.ic_auto'))
                .fillColor(Color.White)
                .width(30)
                .onClick(() => {
                  this.playState.playMode = 'repeat';
                })
            } else if (this.playState.playMode == 'repeat') {
              Image($r('app.media.ic_repeat'))
                .fillColor(Color.White)
                .width(30)
                .onClick(() => {
                  this.playState.playMode = 'random';
                })
            } else {
              Image($r('app.media.ic_random'))
                .fillColor(Color.White)
                .width(30)
                .onClick(() => {
                  this.playState.playMode = 'auto';
                })
            }
            Image($r('app.media.ic_prev'))
              .fillColor(Color.White)
              .width(30)
              .height(30)
              .onClick(async () => {
                await AVPlayerManager.prevPlay();
              })
            Image(this.playState.isPlay ? $r('app.media.ic_paused') : $r('app.media.ic_play'))
              .fillColor(Color.White)
              .width(50)
              .height(50)
              .onClick(async () => {
                await AVPlayerManager.togglePlay();
              })
            Image($r('app.media.ic_next'))
              .fillColor(Color.White)
              .width(30)
              .height(30)
              .onClick(async () => {
                await AVPlayerManager.nextPlay();
              })
            Image($r('app.media.ic_song_list'))
              .fillColor(Color.White)
              .width(30)
              .onClick(() => {
                this.panelHeight = '50%';
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
          .padding({ bottom: 40 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .onClick(() => {
          this.panelHeight = '0%';
        })
        Column() {
          Row() {
            Row() {
              Image($r('app.media.ic_play'))
                .width(20)
                .fillColor('#ff5186')
            }
            .width(50)
            .height(50)
            .justifyContent(FlexAlign.Center)
            Text(`播放列表（${this.playState.playList.length}）`)
              .fontColor(Color.White)
              .fontSize(14)
              .layoutWeight(1)
            Image($r('app.media.ic_close'))
              .fillColor('#ffa49a9a')
              .width(24)
              .height(24)
              .margin({ right: 16 })
              .onClick(() => {
                this.panelHeight = '0%';
              })
          }
          .width('100%')
          .backgroundColor('#ff353333')
          .padding(8)
          .border({ width: { bottom: 1 }, color: '#12ec5c87' })
          List() {
            ForEach(this.playState.playList, (item: SongItemType, index: number) => {
              ListItem() {
                Row() {
                  Text((index + 1).toString())
                    .fontColor('#ffa49a9a')
                    .width(50)
                    .textAlign(TextAlign.Center)
                  Column() {
                    Text(item.title)
                      .fontSize(14)
                      .fontColor(this.playState.playIndex == index ? '#f04c7e' : '#ffa49a9a')
                    Text(item.artist)
                      .fontSize(12)
                      .fontColor(Color.Gray)
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                  Image($r('app.media.ic_more'))
                    .width(24)
                    .fillColor(Color.Gray)
                }
                .width('100%')
                .padding(10)
                .alignItems(VerticalAlign.Center)
                .border({ width: { bottom: 1 }, color: '#12ec5c87' })
                .onClick(async () => {
                  await AVPlayerManager.singPlay(item, this.playState.playList, index);
                })
              }
              .swipeAction({ end: this.deleteButton(index) })
            })
          }
          .layoutWeight(1)
          .width('100%')
          .height('100%')
          .backgroundColor('#ff353333')
        }
        .width('100%')
        .height(this.panelHeight)
        .borderRadius({ topLeft: 20, topRight: 20 })
        .animation({ duration: 300 })
        .visibility(this.panelHeight === '0%' ? Visibility.None : Visibility.Visible)
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#333')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}