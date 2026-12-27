// How many suggestion tags fit before the fold (the mini program core's `cylFoldTags`).

/**
 * The fold of a tag list: whole rows of tags, the fold control as the last tag.
 */
export class CYLSearchTagFold {
  /**
   * For tags of `widths` in `available` px with `spacing` between them, shown in at most `rows` rows with a tail control
   * of `controlWidth` px: how many tags show, and whether the control is needed.
   */
  static fold(widths, available, spacing, controlWidth, rows) {
    const rowsOf = (items) => {
      let row = 1;
      let x = 0;
      for (const width of items) {
        const needed = x === 0 ? width : x + spacing + width;
        if (needed > available && x > 0) {
          row += 1;
          x = width;
        } else {
          x = needed;
        }
      }
      return row;
    };
    if (widths.length === 0) return { visibleCount: 0, needsFold: false };
    if (rowsOf(widths) <= rows) return { visibleCount: widths.length, needsFold: false };
    let count = widths.length;
    while (count > 0 && rowsOf([...widths.slice(0, count), controlWidth]) > rows) count -= 1;
    return { visibleCount: count, needsFold: true };
  }
}
