export class Normalize {
  static text(v: string): string {
    return v ? v : '';
  }

  static num(v: number): number {
    return v ? v : 0;
  }
}
