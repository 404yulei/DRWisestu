export class UiStyle {
  static readonly PRIMARY: string = '#1976D2';
  static readonly PRIMARY_LIGHT: string = '#4FC3F7';
  static readonly PRIMARY_DEEP: string = '#0D47A1';

  static readonly PAGE_TOP: string = '#F3F8FF';
  static readonly PAGE_MID: string = '#EAF3FF';
  static readonly PAGE_BOTTOM: string = '#FDFEFF';

  static readonly BLOOM_CYAN: string = '#404FC3F7';
  static readonly BLOOM_VIOLET: string = '#2EAB47BC';
  static readonly BLOOM_WARM: string = '#26FF8A65';
  static readonly BLOOM_BLUE: string = '#332979FF';

  static readonly GLASS_CARD: string = '#9EFFFFFF';
  static readonly GLASS_CARD_STRONG: string = '#BFFFFFFF';
  static readonly GLASS_INPUT: string = '#8CFFFFFF';
  static readonly GLASS_BORDER: string = '#A6FFFFFF';
  static readonly GLASS_RIM: string = '#F2FFFFFF';
  static readonly HAIRLINE: string = '#1FFFFFFF';

  static readonly HEADER_TOP: string = '#4DFFFFFF';
  static readonly HEADER_BOTTOM: string = '#0DFFFFFF';

  static readonly TEXT_PRIMARY: string = '#1A1A1A';
  static readonly TEXT_SECONDARY: string = '#5B6675';
  static readonly TEXT_HINT: string = '#8A94A3';

  static readonly SHADOW_CARD: string = '#120B3B7A';
  static readonly SHADOW_FLOAT: string = '#2E0B3B7A';
  static readonly GLOW_PRIMARY: string = '#4D1976D2';

  static readonly GLOW_BLUE: string = '#5900A8FF';
  static readonly GLOW_CYAN: string = '#4D00E5FF';
  static readonly GLOW_WHITE: string = '#33FFFFFF';

  static readonly RADIUS_CARD: number = 20;
  static readonly RADIUS_SECTION: number = 22;
  static readonly RADIUS_HERO: number = 24;
  static readonly RADIUS_INPUT: number = 12;
  static readonly RADIUS_BUTTON: number = 14;

  static readonly PAGE_PADDING: number = 16;

  static tint(backgroundValue: string, alphaHex: string): string {
    if (backgroundValue && backgroundValue.length >= 6) {
      return '#' + alphaHex + backgroundValue.substring(0, 6);
    }
    return '#1F1976D2';
  }
}
