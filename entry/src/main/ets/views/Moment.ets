import { getMomentList } from '../apis';
import { MomentListType } from '../models';
@Component
export default struct Moment {
  @State momentList: MomentListType[] = [];
  async aboutToAppear() {
    this.momentList = await getMomentList() as MomentListType[];
  }
  build() {
    Scroll() {
      Column({ space: 16 }) {
        Text('互动广场')
          .fontColor('#fff')
          .width('100%')
          .margin({ top: 10, bottom: 10 })
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
        ForEach(this.momentList, (item: MomentListType) => {
          Row({ space: 12 }) {
            Image(item.avatar)
              .width(40)
              .height(40)
              .borderRadius(40)
              .objectFit(ImageFit.Cover)
            Column({ space: 12 }) {
              Column({ space: 4 }) {
                Text(item.author)
                  .fontColor('#fff')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .width('100%')
                  .textAlign(TextAlign.Start)
                Text(item.content)
                  .fontColor('#aaa9af')
                  .fontSize(12)
                  .maxLines(2)
                  .width('100%')
                  .textAlign(TextAlign.Start)
              }
              Row() {
                Image(item.song.img)
                  .width(65)
                  .height(65)
                  .borderRadius(8)
                  .objectFit(ImageFit.Cover)
                Column({ space: 4 }) {
                  Text(item.song.title)
                    .fontColor('#fff')
                    .fontSize(14)
                    .width('100%')
                    .textAlign(TextAlign.Start)
                  Text(item.song.artist)
                    .fontColor('#888')
                    .fontSize(12)
                    .width('100%')
                    .textAlign(TextAlign.Start)
                }
                .layoutWeight(1)
                .padding({ left: 8 })
                Image($r('app.media.ic_single_play'))
                  .width(24)
                  .height(24)
                  .fillColor('#fff')
                  .margin({ right: 10 })
              }
              .width('100%')
              .height(65)
              .backgroundColor('#333')
              .borderRadius(8)
              .clip(true)
              Row({ space: 30 }) {
                Row({ space: 4 }) {
                  Image($r('app.media.ic_share'))
                    .width(20)
                    .fillColor('#c9c8cd')
                  Text('分享')
                    .fontColor('#9e9da2')
                    .fontSize(12)
                }
                Row({ space: 4 }) {
                  Image($r('app.media.ic_comment_o'))
                    .width(20)
                    .fillColor('#c9c8cd')
                  Text(item.comment.toString())
                    .fontColor('#9e9da2')
                    .fontSize(12)
                }
                Row({ space: 4 }) {
                  Image($r('app.media.ic_like'))
                    .width(20)
                    .fillColor('#c9c8cd')
                  Text(item.like.toString())
                    .fontColor('#9e9da2')
                    .fontSize(12)
                }
              }
            }
            .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
          .padding({ bottom: 16 })
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8 })
    }
    .backgroundColor('#000')
    .width('100%')
    .height('100%')
  }
}