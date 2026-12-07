// Screening audit of a rendered page. Evaluate this whole file as one expression
// (DevTools console, a browser automation JS tool, or Playwright page.evaluate).
// Read-only: it does not click, submit or modify anything. Returns a JSON report.
(() => {
  const SAMPLE_LIMIT = 8;
  const all = (selector, root = document) => [...root.querySelectorAll(selector)];
  const isVisible = (el) => {
    const box = el.getBoundingClientRect();
    return box.width > 0 && box.height > 0 &&
      el.checkVisibility({ checkOpacity: true, checkVisibilityCSS: true });
  };
  const isAboveFold = (el) => {
    const box = el.getBoundingClientRect();
    const top = box.top + scrollY;
    return top < innerHeight && box.bottom + scrollY > 0;
  };
  const describe = (el) => {
    const id = el.id ? `#${el.id}` : '';
    const cls = typeof el.className === 'string' && el.className.trim()
      ? '.' + el.className.trim().split(/\s+/)[0] : '';
    const text = (el.innerText || el.value || el.alt || '').trim().replace(/\s+/g, ' ').slice(0, 50);
    return `${el.tagName.toLowerCase()}${id}${cls}${text ? ` "${text}"` : ''}`;
  };
  const summary = (elements) => ({ count: elements.length, examples: elements.slice(0, SAMPLE_LIMIT).map(describe) });

  const canvas = document.createElement('canvas').getContext('2d', { willReadFrequently: true });
  const toRgba = (cssColor) => {
    canvas.clearRect(0, 0, 1, 1);
    canvas.fillStyle = cssColor;
    canvas.fillRect(0, 0, 1, 1);
    const [r, g, b, a] = canvas.getImageData(0, 0, 1, 1).data;
    return { r, g, b, a: a / 255 };
  };
  const blend = (top, bottom) => ({
    r: top.r * top.a + bottom.r * (1 - top.a),
    g: top.g * top.a + bottom.g * (1 - top.a),
    b: top.b * top.a + bottom.b * (1 - top.a),
    a: 1,
  });
  // Returns null when an image or gradient makes the background unknowable from styles.
  const backgroundOf = (el) => {
    const layers = [];
    for (let node = el; node; node = node.parentElement) {
      const style = getComputedStyle(node);
      if (style.backgroundImage !== 'none') return null;
      const color = toRgba(style.backgroundColor);
      if (color.a > 0) layers.push(color);
      if (color.a === 1) break;
    }
    return layers.reduceRight((under, layer) => blend(layer, under), { r: 255, g: 255, b: 255, a: 1 });
  };
  const luminance = ({ r, g, b }) => {
    const [R, G, B] = [r, g, b].map((v) => {
      const c = v / 255;
      return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
    });
    return 0.2126 * R + 0.7152 * G + 0.0722 * B;
  };
  const contrast = (x, y) => {
    const [hi, lo] = [luminance(x), luminance(y)].sort((m, n) => n - m);
    return (hi + 0.05) / (lo + 0.05);
  };

  const textElements = all('body *').filter((el) =>
    isVisible(el) && [...el.childNodes].some((n) => n.nodeType === 3 && n.textContent.trim().length > 1));
  const lowContrast = [];
  let uncheckedContrast = 0;
  const fontFamilies = new Set();
  const fontSizes = new Set();
  const smallText = [];
  for (const el of textElements) {
    const style = getComputedStyle(el);
    const size = parseFloat(style.fontSize);
    fontFamilies.add(style.fontFamily.split(',')[0].replace(/["']/g, '').trim());
    fontSizes.add(Math.round(size));
    if (size < 14) smallText.push(el);
    const background = backgroundOf(el);
    if (!background) { uncheckedContrast++; continue; }
    const isLarge = size >= 24 || (size >= 18.66 && Number(style.fontWeight) >= 700);
    const ratio = contrast(blend(toRgba(style.color), background), background);
    if (ratio < (isLarge ? 3 : 4.5)) lowContrast.push({ el, ratio: Math.round(ratio * 100) / 100 });
  }

  const interactive = all('a[href], button, input:not([type=hidden]), select, textarea, [role=button]').filter(isVisible);
  const isInlineLink = (el) => el.tagName === 'A' && getComputedStyle(el).display === 'inline';
  const smallTargets = interactive.filter((el) => {
    const box = el.getBoundingClientRect();
    return !isInlineLink(el) && (box.width < 24 || box.height < 24);
  });
  const accessibleName = (el) => (el.innerText || el.value || el.getAttribute('aria-label') ||
    el.getAttribute('title') || el.querySelector('img[alt]')?.alt ||
    el.querySelector('svg title')?.textContent || el.getAttribute('aria-labelledby') || '').trim();
  const unnamed = all('a[href], button, [role=button]').filter((el) => isVisible(el) && !accessibleName(el));

  // A "button-like" element is a likely call to action: it has its own fill or border.
  const looksLikeButton = (el) => {
    const style = getComputedStyle(el);
    const filled = toRgba(style.backgroundColor).a > 0.5;
    const bordered = parseFloat(style.borderTopWidth) > 0 && style.borderTopStyle !== 'none';
    return (filled || bordered) && (el.innerText || el.value || '').trim().length > 0;
  };
  const ctasAboveFold = interactive.filter((el) =>
    el.matches('a, button, input[type=submit], [role=button]') && looksLikeButton(el) && isAboveFold(el));

  const fields = all('input:not([type=hidden]):not([type=submit]):not([type=button]), select, textarea').filter(isVisible);
  const unlabeled = fields.filter((el) => !el.labels?.length && !el.getAttribute('aria-label') && !el.getAttribute('aria-labelledby'));
  const noAutocomplete = fields.filter((el) =>
    !el.getAttribute('autocomplete') && /name|mail|phone|tel|address|postal|zip|city/i.test(`${el.name} ${el.id} ${el.type}`));

  const images = all('img');
  const headings = all('h1, h2, h3, h4, h5, h6').filter(isVisible);
  const mainText = (document.querySelector('main') || document.body).innerText;
  const words = mainText.split(/\s+/).filter(Boolean);
  const sentences = mainText.split(/[.!?]+|\n+/).filter((s) => s.trim().split(/\s+/).length > 2);
  const navigationTiming = performance.getEntriesByType('navigation')[0];
  const resources = performance.getEntriesByType('resource');

  return {
    url: location.href,
    viewport: `${innerWidth}x${innerHeight}`,
    firstScreen: {
      title: document.title,
      h1: all('h1').map((el) => el.innerText.trim()),
      buttonLikeActions: summary(ctasAboveFold),
    },
    content: {
      words: words.length,
      averageWordsPerSentence: sentences.length ? Math.round(words.length / sentences.length) : null,
      headingOutline: headings.slice(0, 25).map((el) => `${el.tagName} ${el.innerText.trim().slice(0, 60)}`),
      linksTotal: all('a[href]').filter(isVisible).length,
      vagueLinkText: summary(all('a[href]').filter((el) =>
        /^(click here|here|read more|more|learn more|aqu[ií]|leer más|más)$/i.test(el.innerText.trim()))),
    },
    typography: {
      fontFamilies: [...fontFamilies],
      distinctFontSizes: [...fontSizes].sort((a, b) => a - b),
      textUnder14px: summary(smallText),
    },
    accessibility: {
      missingLang: !document.documentElement.lang,
      h1Count: all('h1').length,
      imagesWithoutAlt: summary(images.filter((el) => !el.hasAttribute('alt'))),
      linksOrButtonsWithoutName: summary(unnamed),
      fieldsWithoutLabel: summary(unlabeled),
      targetsUnder24px: summary(smallTargets),
      lowContrastText: {
        count: lowContrast.length,
        examples: lowContrast.slice(0, SAMPLE_LIMIT).map(({ el, ratio }) => `${ratio}:1 ${describe(el)}`),
        notCheckedOverImagesOrGradients: uncheckedContrast,
      },
      zoomBlocked: /user-scalable\s*=\s*no|maximum-scale\s*=\s*1(\.0)?\b/i.test(
        document.querySelector('meta[name=viewport]')?.content || ''),
    },
    forms: { visibleFields: fields.length, missingAutocomplete: summary(noAutocomplete) },
    mobileAndLayout: {
      missingViewportMeta: !document.querySelector('meta[name=viewport]'),
      horizontalScroll: document.documentElement.scrollWidth > innerWidth + 1,
    },
    performanceHints: {
      domContentLoadedMs: navigationTiming ? Math.round(navigationTiming.domContentLoadedEventEnd) : null,
      requests: resources.length,
      transferredKB: Math.round(resources.reduce((sum, r) => sum + (r.transferSize || 0), 0) / 1024),
      imagesWithoutDimensions: summary(images.filter((el) => !el.getAttribute('width') || !el.getAttribute('height'))),
      lazyImagesAboveFold: summary(images.filter((el) => el.loading === 'lazy' && isVisible(el) && isAboveFold(el))),
      oversizedImages: summary(images.filter((el) =>
        isVisible(el) && el.naturalWidth > el.getBoundingClientRect().width * devicePixelRatio * 1.5)),
    },
    reviewByHand: {
      autoplayMedia: summary(all('video[autoplay], audio[autoplay]')),
      possibleCarousels: summary(all('[class*=carousel i], [class*=slider i], [class*=swiper i]').filter(isVisible)),
      possibleUrgencyClaims: (mainText.match(
        /.{0,40}(only \d+ left|hurry|ends (soon|in)|\d+ people (are )?(viewing|watching)|solo quedan|últimas unidades|termina (en|pronto)).{0,40}/gi) || [])
        .slice(0, SAMPLE_LIMIT),
      precheckedBoxes: summary(all('input[type=checkbox]').filter((el) => el.defaultChecked)),
    },
  };
})()
