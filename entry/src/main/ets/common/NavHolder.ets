export class NavHolder {
  private static stack: NavPathStack | null = null;

  static setStack(stack: NavPathStack): void {
    NavHolder.stack = stack;
  }

  static getStack(): NavPathStack {
    if (NavHolder.stack === null) {
      NavHolder.stack = new NavPathStack();
    }
    return NavHolder.stack;
  }

  static push(name: string, param: Object): void {
    NavHolder.getStack().pushPathByName(name, param);
  }

  static pop(): void {
    if (NavHolder.stack !== null) {
      NavHolder.stack.pop();
    }
  }

  static clearAll(): void {
    if (NavHolder.stack !== null) {
      NavHolder.stack.clear();
    }
  }
}
