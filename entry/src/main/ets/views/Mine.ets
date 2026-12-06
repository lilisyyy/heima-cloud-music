import { getSongList } from '../apis/index';
import { SongItemType, SongItem } from '../models';
@Component
struct SongCard {
  @Prop songs: SongItemType[] = [];
  build() {
    List({ space: 6 }) {
      ForEach(this.songs, (item: SongItemType) => {
        ListItem() {
          Stack() {
            Image(item.img)
              .width('100%')
              .height('100%')
              .objectFit(ImageFit.Cover)
          }
          .width('100%')
          .aspectRatio(1)
          .borderRadius(6)
          .clip(true)
        }
      }, (item: SongItemType) => item.id)
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
@Entry
@Component
struct Mine {
  @State showList: SongItemType[][] = [[], [], [], []];
  async aboutToAppear() {
    const songList: SongItemType[] = await getSongList() as SongItemType[];
    [0,1,2,3].forEach((item: number) => {
      this.showList[item] = songList.map(item => new SongItem(item))
        .sort(() => Math.random() - 0.5);
    });
  }
  build() {
    Column() {
      Row() {
        SongCard({ songs: this.showList[0] })
          .width('25%')
          .margin({ left: -20 });
        SongCard({ songs: this.showList[1] })
          .width('25%')
          .margin({ left: 10 });
        SongCard({ songs: this.showList[2] })
          .width('25%')
          .margin({ left: 10 });
        SongCard({ songs: this.showList[3] })
          .width('25%')
          .margin({ left: 10, right: -20 });
      }
      .width('100%')
      .height('75%')
      .backgroundColor('#000')
      Column() {
        Column() {
          Stack() {
            Image($r('app.media.logo'))
              .width(65)
              .aspectRatio(1)
              .objectFit(ImageFit.Contain)
          }
          .width(80)
          .aspectRatio(1)
          .borderRadius(40)
          .backgroundColor(Color.Black)
          .offset({ y: -40 })
          Column({ space: 12 }) {
            Row({ space: 8 }) {
              Text('黑马云音乐')
                .fontColor(Color.White)
                .fontSize(20)
              Image($r('app.media.ic_vip'))
                .width(40)
            }
            .offset({ y: -15 })
            Row() {
              Image($r('app.media.ic_boy'))
                .width(14)
                .fillColor('#ff23496b')
                .margin({ right: 4 })
              Text('00后')
                .fontColor('#555')
                .margin({ right: 12 })
                .fontSize(14)
              Text('双子座')
                .fontColor('#555')
                .margin({ right: 12 })
                .fontSize(14)
              Text('北京')
                .fontColor('#555')
                .margin({ right: 12 })
                .fontSize(14)
              Text('歌龄·2年')
                .fontColor('#555')
                .margin({ right: 12 })
                .fontSize(14)
            }
            Row() {
              Text('1 关注')
                .fontColor('#555')
                .margin({ right: 12 })
                .fontSize(14)
              Text('10万 粉丝')
                .fontColor('#555')
                .margin({ right: 12 })
                .fontSize(14)
              Text('167万 赞')
                .fontColor('#555')
                .margin({ right: 12 })
                .fontSize(14)
            }
          }
        }
      }
      .width('100%')
      .height('25%')
      .backgroundColor('#121215')
    }
    .width('100%')
    .height('100%')
  }
}
export default Mine