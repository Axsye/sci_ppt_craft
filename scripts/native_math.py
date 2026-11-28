"""Insert native, editable Office Math into PowerPoint text paragraphs.

Example::
    from native_math import replace_math_in_pptx
    replace_math_in_pptx('input.pptx', 'output.pptx', {
        '{{EQ1}}': {'mathml': '<mi>x</mi><mo>=</mo><mn>1</mn>'},
    }, font_size=22)

The placeholder may occupy a complete DrawingML run or part of one. Surrounding
text, paragraph styles and bullets are preserved. Placeholders must not be split
between runs. A complete-paragraph placeholder becomes a display equation;
otherwise an inline equation is used. MathML is converted with Microsoft's
installed Office XSLT, then adapted to PowerPoint DrawingML run properties.

CLI::
    python native_math.py input.pptx output.pptx replacements.json --font-size 22

Each equation uses {"mathml": "<math ...>...</math>"} or a MathML fragment.
Set nowrap=True in an equation's specification to keep that complete expression
on one line. It uses native OMML m:box/m:noBreak and remains fully editable.
"""

from __future__ import annotations

import argparse
import copy
import json
import re
from pathlib import Path
from zipfile import ZipFile

from lxml import etree as E

NS = {
    'a': 'http://schemas.openxmlformats.org/drawingml/2006/main',
    'a14': 'http://schemas.microsoft.com/office/drawing/2010/main',
    'm': 'http://schemas.openxmlformats.org/officeDocument/2006/math',
    'w': 'http://schemas.openxmlformats.org/wordprocessingml/2006/main',
}
for _prefix, _uri in NS.items():
    E.register_namespace(_prefix, _uri)

XSLT_PATH = None
MML_NS = 'http://www.w3.org/1998/Math/MathML'


def find_office_xslt():
    """Locate the Office MathML converter without a user-specific path."""
    candidates = [
        Path('C:/Program Files/Microsoft Office/root/Office16/MML2OMML.XSL'),
        Path('C:/Program Files (x86)/Microsoft Office/root/Office16/MML2OMML.XSL'),
        Path('C:/Program Files/Microsoft Office/Office16/MML2OMML.XSL'),
    ]
    for candidate in candidates:
        if candidate.is_file():
            return candidate
    raise FileNotFoundError('MML2OMML.XSL not found. Supply --xslt-path or xslt_path.')


def _q(prefix, name):
    return f'{{{NS[prefix]}}}{name}'


def _drawing_run_properties(base, font_size, color=None):
    result = copy.deepcopy(base) if base is not None else E.Element(_q('a', 'rPr'))
    result.tag = _q('a', 'rPr')
    result.set('sz', str(round(font_size * 100)))
    result.set('lang', 'en-US')
    # OMML applies mathematical italics itself. Inherited ordinary text styles
    # must not turn units italic or suppress variable italics.
    for name in ('i', 'b', 'baseline', 'spc', 'u'):
        result.attrib.pop(name, None)
    for child in list(result):
        if child.tag in {_q('a', x) for x in ('latin', 'ea', 'cs', 'sym')}:
            result.remove(child)
        if color and child.tag in {_q('a', x) for x in ('solidFill', 'noFill', 'gradFill', 'pattFill')}:
            result.remove(child)
    if color:
        fill = E.SubElement(result, _q('a', 'solidFill'))
        E.SubElement(fill, _q('a', 'srgbClr'), val=color.lstrip('#'))
    E.SubElement(result, _q('a', 'latin'), typeface='Cambria Math')
    E.SubElement(result, _q('a', 'ea'), typeface='Cambria Math')
    E.SubElement(result, _q('a', 'cs'), typeface='Cambria Math')
    return result


def make_math(spec, *, font_size=22, display=False, run_properties=None, xslt_path=XSLT_PATH):
    """Return an a14:m element. spec is a MathML string or specification dict."""
    if isinstance(spec, str):
        spec = {'mathml': spec}
    if not isinstance(spec, dict) or not isinstance(spec.get('mathml'), str):
        raise ValueError('Each replacement must contain a MathML string')
    if font_size <= 0:
        raise ValueError('font_size must be positive')
    mathml = spec['mathml']
    if '<math' not in mathml:
        mathml = f'<math xmlns="{MML_NS}">{mathml}</math>'
    transform = E.XSLT(E.parse(str(xslt_path or find_office_xslt())))
    omath = transform(E.fromstring(mathml.encode('utf-8'))).getroot()
    props = _drawing_run_properties(run_properties, font_size, spec.get('color'))
    display = spec.get('display', display)
    # A professional skewed fraction keeps inline text at a normal line height;
    # a display equation uses the conventional horizontal fraction rule.
    fraction_type = spec.get('fraction_type', 'bar' if display else 'skw')
    if fraction_type not in ('bar', 'skw', 'lin', 'noBar'):
        raise ValueError('fraction_type must be bar, skw, lin, or noBar')
    for fraction in omath.iter(_q('m', 'f')):
        fpr = fraction.find(_q('m', 'fPr'))
        if fpr is None:
            fpr = E.Element(_q('m', 'fPr'))
            fraction.insert(0, fpr)
        ftype = fpr.find(_q('m', 'type'))
        if ftype is None:
            ftype = E.SubElement(fpr, _q('m', 'type'))
        ftype.set(_q('m', 'val'), fraction_type)

    # Office's transform outputs Word-style math; PowerPoint math uses a:rPr.
    for word_props in list(omath.iter(_q('w', 'rPr'))):
        word_props.getparent().remove(word_props)
    for math_run in omath.iter(_q('m', 'r')):
        for old in list(math_run):
            if old.tag == _q('a', 'rPr'):
                math_run.remove(old)
        index = 1 if len(math_run) and math_run[0].tag == _q('m', 'rPr') else 0
        math_run.insert(index, copy.deepcopy(props))
    # Operator controls carry nominal size too; scripts retain Office's natural
    # reduced size, exactly like an equation entered using Insert > Equation.
    for pr in list(omath.iter()):
        local = E.QName(pr).localname
        if E.QName(pr).namespace == NS['m'] and local.endswith('Pr') and local not in ('rPr', 'ctrlPr', 'oMathParaPr'):
            ctrl = pr.find(_q('m', 'ctrlPr'))
            if ctrl is None:
                ctrl = E.SubElement(pr, _q('m', 'ctrlPr'))
            ctrl.append(copy.deepcopy(props))

    if spec.get('nowrap', False):
        # Keep selected ranges/value expressions together when the surrounding
        # paragraph wraps. Do not force this globally: long equations may need
        # legitimate mathematical line breaks in narrow text columns.
        box = E.Element(_q('m', 'box'))
        box_pr = E.SubElement(box, _q('m', 'boxPr'))
        E.SubElement(box_pr, _q('m', 'noBreak'), {_q('m', 'val'): 'on'})
        ctrl = E.SubElement(box_pr, _q('m', 'ctrlPr'))
        ctrl.append(copy.deepcopy(props))
        expression = E.SubElement(box, _q('m', 'e'))
        for child in list(omath):
            expression.append(child)
        omath.append(box)

    wrapper = E.Element(_q('a14', 'm'), nsmap={'a14': NS['a14'], 'm': NS['m']})
    if display:
        para = E.SubElement(wrapper, _q('m', 'oMathPara'))
        if spec.get('math_align'):
            ppr = E.SubElement(para, _q('m', 'oMathParaPr'))
            E.SubElement(ppr, _q('m', 'jc'), {_q('m', 'val'): spec['math_align']})
        para.append(omath)
    else:
        wrapper.append(omath)
    return wrapper


def _text_run(original, text):
    result = copy.deepcopy(original)
    node = result.find(_q('a', 't'))
    node.text = text
    node.set('{http://www.w3.org/XML/1998/namespace}space', 'preserve')
    return result


def replace_math_in_pptx(input_path, output_path, replacements, *, font_size=22, strict=True, xslt_path=XSLT_PATH):
    """Replace tokens with native equations and return replacement counts.

    replacements: {placeholder: mathml_string_or_spec}. Each token can appear
    more than once. By default every supplied token must occur at least once.
    No mutation is made until the complete archive has passed strict checking.
    """
    input_path, output_path = Path(input_path), Path(output_path)
    if input_path.resolve() == output_path.resolve():
        raise ValueError('Use a different output path to preserve the input deck')
    if not replacements or not all(isinstance(k, str) and k for k in replacements):
        raise ValueError('Supply nonempty placeholder strings')
    pattern = re.compile('|'.join(re.escape(token) for token in sorted(replacements, key=len, reverse=True)))
    counts = {token: 0 for token in replacements}
    updates = {}
    with ZipFile(input_path) as source:
        for info in source.infolist():
            if not re.fullmatch(r'ppt/slides/slide\d+\.xml', info.filename):
                continue
            data = source.read(info.filename)
            root = E.fromstring(data)
            changed = False
            for paragraph in root.iter(_q('a', 'p')):
                original_text = ''.join(paragraph.itertext()).strip()
                for run in list(paragraph):
                    if run.tag != _q('a', 'r'):
                        continue
                    text_node = run.find(_q('a', 't'))
                    content = (text_node.text or '') if text_node is not None else ''
                    matches = list(pattern.finditer(content))
                    if not matches:
                        continue
                    inserted, end = [], 0
                    for match in matches:
                        if match.start() > end:
                            inserted.append(_text_run(run, content[end:match.start()]))
                        token = match.group()
                        display = original_text == token
                        inserted.append(make_math(replacements[token], font_size=font_size, display=display,
                                                  run_properties=run.find(_q('a', 'rPr')), xslt_path=xslt_path))
                        counts[token] += 1
                        end = match.end()
                    if end < len(content):
                        inserted.append(_text_run(run, content[end:]))
                    pos = paragraph.index(run)
                    paragraph.remove(run)
                    for offset, new_run in enumerate(inserted):
                        paragraph.insert(pos + offset, new_run)
                    changed = True
            if changed:
                updates[info.filename] = E.tostring(root, xml_declaration=True, encoding='UTF-8', standalone=True)
        missing = [token for token, count in counts.items() if not count]
        if strict and missing:
            raise ValueError(f'Placeholders not found (or split between text runs): {missing}')
        entries = [(info, updates.get(info.filename, source.read(info.filename))) for info in source.infolist()]
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(output_path, 'w') as output:
        for info, data in entries:
            output.writestr(info, data)
    return counts


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('input')
    parser.add_argument('output')
    parser.add_argument('replacements', help='UTF-8 JSON object: placeholder -> MathML string or specification')
    parser.add_argument('--font-size', type=float, default=22)
    parser.add_argument('--allow-missing', action='store_true')
    parser.add_argument('--xslt-path', type=Path)
    args = parser.parse_args()
    specs = json.loads(Path(args.replacements).read_text(encoding='utf-8-sig'))
    print(json.dumps(replace_math_in_pptx(args.input, args.output, specs,
                                        font_size=args.font_size, strict=not args.allow_missing, xslt_path=args.xslt_path), ensure_ascii=False, indent=2))


if __name__ == '__main__':
    main()
