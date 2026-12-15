// The address of a submitted text, the observers of a page load state and the engine rule: the same cases as the Android
// tests CYLSearchIconEnginesTest and CYLSearchURLCompletionTest.
import { describe, expect, it } from '@jest/globals';
import { CYLSearchIconEngines } from '../CYLSearchResources';
import {
  CYLSearchPageLoadState,
  CYLSearchURLCompletion,
} from '../CYLSearchWebSupport';

const { address } = CYLSearchURLCompletion;

describe('CYLSearchURLCompletion.address', () => {
  it('completes a web address and searches any other text', () => {
    expect(address('example.com')).toBe('https://example.com');
    expect(address('localhost:8080')).toBe('http://localhost:8080');
    expect(address('https://a.com/x')).toBe('https://a.com/x');
    expect(address('hello world')).toBe(
      'https://www.google.com/search?q=hello%20world'
    );
    expect(address("a+b*c'")).toBe(
      'https://www.google.com/search?q=a%2Bb%2Ac%27'
    );
    expect(address('   ')).toBe('');
    expect(address('cats', 'https://x.test/?q={query}')).toBe(
      'https://x.test/?q=cats'
    );
  });
});

describe('CYLSearchPageLoadState observers', () => {
  it('hear phase and progress changes until removed', () => {
    const state = new CYLSearchPageLoadState();
    const heard: number[] = [];
    const token = state.addChangeObserver((s) => heard.push(s.progress));
    state.pageStarted('https://a.com');
    state.progressChanged(0.5);
    state.removeChangeObserver(token);
    state.pageFinished('https://a.com');
    expect(heard).toEqual([0, 0.5]);
  });
});

describe('CYLSearchIconEngines.resolve', () => {
  it('plays the only loaded engine besides GIF', () => {
    expect(CYLSearchIconEngines.resolve(null, ['Lottie', 'GIF'])).toBe(
      'Lottie'
    );
  });

  it('plays GIF only when it is named', () => {
    expect(CYLSearchIconEngines.resolve(null, ['GIF'])).toBeNull();
    expect(CYLSearchIconEngines.resolve('gif', ['GIF'])).toBe('GIF');
  });

  it('needs a name among several loaded engines, else none plays', () => {
    const loaded = ['Lottie', 'Rive', 'GIF'];
    expect(CYLSearchIconEngines.resolve(null, loaded)).toBeNull();
    expect(CYLSearchIconEngines.resolve('rive', loaded)).toBe('Rive');
    expect(CYLSearchIconEngines.resolve('SVGA', loaded)).toBeNull();
    expect(CYLSearchIconEngines.resolve(null, [])).toBeNull();
  });
});
