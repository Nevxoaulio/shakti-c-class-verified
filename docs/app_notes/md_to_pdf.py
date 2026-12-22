#!/usr/bin/env python3
import sys, textwrap

def esc(s):
    return s.replace('\\', '\\\\').replace('(', '\\(').replace(')', '\\)')

def main():
    inp, out = sys.argv[1], sys.argv[2]
    lines = []
    for raw in open(inp, encoding='utf-8'):
        raw = raw.rstrip('\n')
        if not raw.strip():
            lines.append('')
            continue
        s = raw.lstrip('#').strip() if raw.startswith('#') else raw
        w = textwrap.wrap(s, 95) or ['']
        lines.extend(w)
    pages = [lines[i:i+50] for i in range(0, len(lines), 50)] or [['']]
    objs = []
    kids = []
    # reserve 1 catalog, 2 pages, 3 font
    next_num = 4
    page_objs = []
    for pg in pages:
        content_num = next_num; next_num += 1
        page_num = next_num; next_num += 1
        y = 750
        stream_lines = []
        for ln in pg:
            stream_lines.append(f"BT /F1 11 Tf 50 {y} Td ({esc(ln)}) Tj ET")
            y -= 14
        stream = "\n".join(stream_lines).encode('latin-1', 'replace')
        page_objs.append((page_num, content_num, stream))
        kids.append(page_num)
    objects = {}
    objects[1] = b"<< /Type /Catalog /Pages 2 0 R >>"
    kids_str = " ".join(f"{k} 0 R" for k in kids)
    objects[2] = f"<< /Type /Pages /Kids [{kids_str}] /Count {len(kids)} >>".encode()
    objects[3] = b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>"
    for page_num, content_num, stream in page_objs:
        objects[page_num] = (f"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] "
                             f"/Resources << /Font << /F1 3 0 R >> >> "
                             f"/Contents {content_num} 0 R >>").encode()
        objects[content_num] = (f"<< /Length {len(stream)} >>\nstream\n").encode() + stream + b"\nendstream"
    # build xref
    max_num = max(objects)
    outb = bytearray()
    outb += b"%PDF-1.4\n"
    offsets = [0] * (max_num + 1)
    for i in range(1, max_num + 1):
        if i not in objects:
            objects[i] = b"<< >>"
        offsets[i] = len(outb)
        outb += f"{i} 0 obj\n".encode() + objects[i] + b"\nendobj\n"
    xref_pos = len(outb)
    outb += f"xref\n0 {max_num+1}\n".encode()
    outb += b"0000000000 65535 f \n"
    for i in range(1, max_num + 1):
        outb += f"{offsets[i]:010d} 00000 n \n".encode()
    outb += f"trailer\n<< /Size {max_num+1} /Root 1 0 R >>\nstartxref\n{xref_pos}\n%%EOF\n".encode()
    open(out, 'wb').write(outb)
    print("wrote", out)

if __name__ == '__main__':
    main()
