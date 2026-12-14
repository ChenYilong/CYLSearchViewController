// CYLSearchIconEngines for the mini program: the animation engines that can play the animated search icon, by the type
// names of CYLAnimatedItem (iOS `CYLSearchIconEngines`). Plain text logic, no view.
'use strict';

let registered = [];

/**
 * The engines of the animated search icon. An engine is in the app when the page registered it with
 * `setRegisteredEngines` (a mini program has no way to ask a plugin library at run time); GIF is built in.
 */
class CYLSearchIconEngines {
  /**
   * Tells the core which engines the app loaded (`['Lottie', 'Rive']`): the page passes the list once at start.
   */
  static setRegisteredEngines(names) {
    registered = Array.isArray(names) ? names.slice() : [];
  }

  /**
   * The engines the app loaded: those it registered, and GIF.
   */
  static available() {
    return CYLSearchIconEngines.all.filter((name) => name === CYLSearchIconEngines.gif
      || registered.some((entry) => String(entry).toLowerCase() === name.toLowerCase()));
  }

  /**
   * What the bar plays with: `preferred` when it is loaded; else the only engine besides GIF (GIF is built in, so it
   * plays only when named); else undefined (none, or several and none named).
   */
  static resolve(preferred, available) {
    if (preferred) return available.find((name) => name.toLowerCase() === String(preferred).toLowerCase());
    const loaded = available.filter((name) => name.toLowerCase() !== 'gif');
    return loaded.length === 1 ? loaded[0] : undefined;
  }

  /**
   * The built-in search icon file of an engine (a path relative to a component folder of this package), or undefined
   * (PAG has none).
   */
  static fileOf(engine) {
    const files = { Lottie: 'CYLSearchIcon.json', GIF: 'CYLSearchIcon.gif', Rive: 'CYLSearchIcon.riv', SVGA: 'CYLSearchIcon.svga' };
    return files[engine] ? `../images/${files[engine]}` : undefined;
  }
}

/** The Lottie engine. */
CYLSearchIconEngines.lottie = 'Lottie';
/** The GIF engine. */
CYLSearchIconEngines.gif = 'GIF';
/** The Rive engine (artboard `SEARCH`, state machine `SEARCH_Interactivity`, input `active`). */
CYLSearchIconEngines.rive = 'Rive';
/** The PAG engine (no built-in file). */
CYLSearchIconEngines.pag = 'PAG';
/** The SVGA engine. */
CYLSearchIconEngines.svga = 'SVGA';
/** Every engine type. */
CYLSearchIconEngines.all = ['Lottie', 'GIF', 'Rive', 'PAG', 'SVGA'];

module.exports = { CYLSearchIconEngines };
