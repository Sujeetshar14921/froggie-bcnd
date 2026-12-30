/** Shared LaTeX formatting & offline TeX cache font helpers for all multi-document templates. */

const TEXT_MATH_REPLACEMENTS: Array<[RegExp, string]> = [
  [/\\implies(?![a-zA-Z])/g, ' => '],
  [/\\rightarrow(?![a-zA-Z])|\\to(?![a-zA-Z])/g, ' -> '],
  [/\\leftarrow(?![a-zA-Z])/g, ' <- '],
  [/\\le(?![a-zA-Z])|\\leq(?![a-zA-Z])/g, ' <= '],
  [/\\ge(?![a-zA-Z])|\\geq(?![a-zA-Z])/g, ' >= '],
  [/\\neq(?![a-zA-Z])/g, ' != '],
  [/\\approx(?![a-zA-Z])/g, ' ~ '],
  [/\\equiv(?![a-zA-Z])/g, ' === '],
  [/\\pm(?![a-zA-Z])/g, '\\textpm{}'],
  [/\\times(?![a-zA-Z])/g, '\\texttimes{}'],
  [/\\cdot(?![a-zA-Z])/g, '\\textperiodcentered{}'],
  [/\\sum(?![a-zA-Z])/g, 'sum'],
  [/\\prod(?![a-zA-Z])/g, 'prod'],
  [/\\int(?![a-zA-Z])/g, 'integral'],
  [/\\infty(?![a-zA-Z])/g, 'inf'],
  [/\\forall(?![a-zA-Z])/g, 'for all '],
  [/\\exists(?![a-zA-Z])/g, 'exists '],
  [/\\in(?![a-zA-Z])/g, ' in '],
  [/\\notin(?![a-zA-Z])/g, ' not in '],
  [/\\cap(?![a-zA-Z])/g, ' intersect '],
  [/\\cup(?![a-zA-Z])/g, ' union '],
  [/\\prec(?![a-zA-Z])/g, ' < '],
  [/\\alpha(?![a-zA-Z])/g, 'alpha'],
  [/\\beta(?![a-zA-Z])/g, 'beta'],
  [/\\gamma(?![a-zA-Z])/g, 'gamma'],
  [/\\delta(?![a-zA-Z])/g, 'delta'],
  [/\\Delta(?![a-zA-Z])/g, 'Delta'],
  [/\\varepsilon(?![a-zA-Z])|\\epsilon(?![a-zA-Z])/g, 'eps'],
  [/\\eta(?![a-zA-Z])/g, 'eta'],
  [/\\theta(?![a-zA-Z])/g, 'theta'],
  [/\\kappa(?![a-zA-Z])/g, 'kappa'],
  [/\\lambda(?![a-zA-Z])/g, 'lambda'],
  [/\\mu(?![a-zA-Z])/g, 'mu'],
  [/\\pi(?![a-zA-Z])/g, 'pi'],
  [/\\Pi(?![a-zA-Z])/g, 'Pi'],
  [/\\rho(?![a-zA-Z])/g, 'rho'],
  [/\\sigma(?![a-zA-Z])/g, 'sigma'],
  [/\\Sigma(?![a-zA-Z])/g, 'Sigma'],
  [/\\tau(?![a-zA-Z])/g, 'tau'],
  [/\\varphi(?![a-zA-Z])|\\phi(?![a-zA-Z])/g, 'phi'],
  [/\\Phi(?![a-zA-Z])/g, 'Phi'],
  [/\\Omega(?![a-zA-Z])/g, 'Omega'],
  [/\^\\top(?![a-zA-Z])/g, '\u0001T\u0002'],
  [/\^\\prime(?![a-zA-Z])/g, "'"],
  [/\^\\circ(?![a-zA-Z])/g, '\\textdegree{}'],
  [/\^\\ddagger(?![a-zA-Z])/g, '\u0001*\u0002'],
  [/\^\\dagger(?![a-zA-Z])/g, '\u0001+\u0002'],
  [/\\mathcal\{([^{}]+)\}/g, '$1'],
  [/\\mathbb\{([^{}]+)\}/g, '$1'],
  [/\\mathbf\{([^{}]+)\}/g, '$1'],
  [/\\boldsymbol\{([^{}]+)\}/g, '$1'],
  [/\\mathrm\{([^{}]+)\}/g, '$1'],
  [/\\operatorname\{([^{}]+)\}/g, '$1'],
  [/\\overline\{([^{}]+)\}/g, '$1'],
  [/\\text(?:rm|sf|tt|bf|it)?\{([^{}]+)\}/g, '$1'],
  [/\\left\\\|/g, '||'],
  [/\\right\\\|/g, '||'],
  [/\\\|/g, '||'],
  [/\\left\(|\\left\[|\\left\\\{/g, '('],
  [/\\right\)|\\right\]|\\right\\\}/g, ')'],
  [/\\frac\{([^{}]+)\}\{([^{}]+)\}/g, '($1)/($2)'],
  [/\\sqrt\{([^{}]+)\}/g, 'sqrt($1)'],
  [/\\argmax(?![a-zA-Z])/g, 'argmax'],
  [/\\argmin(?![a-zA-Z])/g, 'argmin'],
  [/\\max(?![a-zA-Z])/g, 'max'],
  [/\\min(?![a-zA-Z])/g, 'min'],
  [/\\log(?![a-zA-Z])/g, 'log'],
  [/\\exp(?![a-zA-Z])/g, 'exp'],
  [/\\arg(?![a-zA-Z])/g, 'arg'],
  [/\\inf(?![a-zA-Z])/g, 'inf'],
  [/\\sup(?![a-zA-Z])/g, 'sup'],
  [/\\Pr(?![a-zA-Z])/g, 'Pr'],
  [/\\cos(?![a-zA-Z])/g, 'cos'],
  [/\\sin(?![a-zA-Z])/g, 'sin'],
  [/\\dot\{([^{}]+)\}/g, 'd($1)/dt'],
  [/\\hat\{([^{}]+)\}/g, '$1*'],
  [/\\tilde\{([^{}]+)\}/g, '$1~'],
  [/\\bar\{([^{}]+)\}/g, '$1'],
  [/\\top(?![a-zA-Z])/g, 'T'],
  [/\\dagger(?![a-zA-Z])/g, '+'],
  [/\\ddagger(?![a-zA-Z])/g, '*'],
  [/\\circ(?![a-zA-Z])/g, '\\textdegree{}'],
  [/\\partial(?![a-zA-Z])/g, 'd'],
  [/\\nabla(?![a-zA-Z])/g, 'grad'],
  [/\\langle(?![a-zA-Z])/g, '<'],
  [/\\rangle(?![a-zA-Z])/g, '>'],
  [/\\ll(?![a-zA-Z])/g, ' << '],
  [/\\gg(?![a-zA-Z])/g, ' >> '],
  [/\\mid(?![a-zA-Z])/g, ' | '],
  [/\\parallel(?![a-zA-Z])/g, ' || '],
  [/\\dots(?![a-zA-Z])|\\cdots(?![a-zA-Z])|\\ldots(?![a-zA-Z])/g, '...'],
  [/\\;\s*|\\quad(?![a-zA-Z])|\\qquad(?![a-zA-Z])/g, '  '],
  [/\\big[lr]?(?![a-zA-Z])|\\Big[lr]?(?![a-zA-Z])/g, ''],
  [/\\textemdash\{\}/g, '--'],
];

const SUP_OPEN = '\\raisebox{0.42ex}{\\rmfamily\\fontsize{5}{6}\\selectfont ';

function convertMathExprToCleanText(expr: string): string {
  let out = expr
    .trim()
    .replace(/\\\[/g, '')
    .replace(/\\\]/g, '')
    .replace(/\\setminus(?![a-zA-Z])/g, ' / ')
    .replace(/\\begin\{bmatrix\}|\\end\{bmatrix\}/g, '')
    .replace(/\\\\/g, '; ');

  for (let pass = 0; pass < 6; pass += 1) {
    for (const [pattern, replacement] of TEXT_MATH_REPLACEMENTS) {
      out = out.replace(pattern, replacement);
    }
    out = out
      .replace(/\^\{([^{}]+)\}/g, '\u0001$1\u0002')
      .replace(/_\{([^{}]+)\}/g, '[$1]');
  }

  return out
    .replace(/\\_/g, '_')
    .replace(/\\[,!:]/g, ' ')
    .replace(/\u0001/g, SUP_OPEN)
    .replace(/\u0002/g, '}')
    .replace(/(?<!\\)\^([a-zA-Z0-9*+-])/g, `${SUP_OPEN}$1}`)
    .replace(/(?<!\\)\^/g, '\\textasciicircum{}')
    .replace(/\s+/g, ' ')
    .trim();
}

/** Converts LaTeX text, inline $math$, and `code` ticks into pure cached-font-safe TeX. */
export function toCachedTexText(raw: string): string {
  let out = raw
    .replace(/\\\[/g, '')
    .replace(/\\\]/g, '')
    .replace(/(?<!\\)#/g, '\\#')
    .replace(/(?<!\\)%/g, '\\%')
    .replace(/(?<!\\)&/g, '\\&');

  out = out.replace(/(?<!\\)\$([^$]+?)(?<!\\)\$/g, (_full, inner: string) =>
    convertMathExprToCleanText(inner),
  );

  out = out.replace(/`([^`]+)`/g, (_full, code: string) =>
    code.replace(/\\_/g, '_').replace(/_/g, '\\_'),
  );

  out = out
    .replace(/(?<!\\)\^([a-zA-Z0-9*+-])/g, `${SUP_OPEN}$1}`)
    .replace(/(?<!\\)\^/g, '\\textasciicircum{}')
    .replace(/(?<!\\)_/g, '\\_');
  return out;
}

/** Converts display equations cleanly into cached-font-safe expression text. */
export function toCachedTexEquation(raw: string): string {
  return convertMathExprToCleanText(raw)
    .replace(/(?<!\\)#/g, '\\#')
    .replace(/(?<!\\)&/g, '\\&')
    .replace(/(?<!\\)%/g, '\\%')
    .replace(/(?<!\\)_/g, '\\_');
}
