export class ManagerColor {
  static getColor(id: string): string {
    switch (id) {
      case '01':
        return '#70da98';
      case '02':
        return '#3078ff';
      case '03':
        return '#6ba8f8';
      case '04':
        return '#fe9b72';
      case '05':
        return '#f7bd69';
      case '06':
        return '#21bb5d';
      default:
        return '#00000000';
    }
  }
}
