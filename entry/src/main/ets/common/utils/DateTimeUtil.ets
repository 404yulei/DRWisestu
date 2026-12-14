export class DateTimeUtil {
  static pad2(value: number): string {
    if (value < 10) {
      return '0' + value.toString();
    }
    return value.toString();
  }

  static formatDate(date: Date): string {
    return date.getFullYear().toString() + '-' + DateTimeUtil.pad2(date.getMonth() + 1) + '-' + DateTimeUtil.pad2(
      date.getDate());
  }

  static formatDateHourMinute(date: Date): string {
    return DateTimeUtil.formatDate(date) + ' ' + DateTimeUtil.pad2(date.getHours()) + ':' + DateTimeUtil.pad2(
      date.getMinutes());
  }

  static nowDateHourMinute(): string {
    return DateTimeUtil.formatDateHourMinute(new Date());
  }
}
