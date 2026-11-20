// Builds ScamShield-Technical-Report.docx from content.json.
// Usage: NODE_PATH=<folder with node_modules containing "docx"> node make_docx.js
const fs = require("fs");
const path = require("path");
const {
  Document, Packer, Paragraph, TextRun, ImageRun, Table, TableRow, TableCell, WidthType,
  AlignmentType, BorderStyle, HeadingLevel, Footer, PageNumber, ShadingType,
} = require("docx");

const here = __dirname;
const F = "Arial";
const content = JSON.parse(fs.readFileSync(path.join(here, "content.json"), "utf8"));

function pngSize(buf) { return { w: buf.readUInt32BE(16), h: buf.readUInt32BE(20) }; }

function image(file, opts, alt) {
  const data = fs.readFileSync(path.join(here, file));
  const { w, h } = pngSize(data);
  let width, height;
  if (opts.width) { width = opts.width; height = Math.round((h * width) / w); }
  else { height = opts.height; width = Math.round((w * height) / h); }
  return new ImageRun({
    type: "png", data, transformation: { width, height },
    altText: { title: alt, description: alt, name: path.basename(file) },
  });
}

const body = (text) => new Paragraph({ spacing: { after: 120, line: 276 }, children: [new TextRun({ text: text, font: F })] });

const children = [
  new Paragraph({ heading: HeadingLevel.TITLE, spacing: { after: 60 }, children: [new TextRun({ text: content.title, font: F })] }),
  new Paragraph({ spacing: { after: 40 }, children: [new TextRun({ text: content.subtitle, font: F, bold: true, size: 26 })] }),
  new Paragraph({ spacing: { after: 40 }, children: [new TextRun({ text: content.course, font: F })] }),
  new Paragraph({
    spacing: { after: 240 },
    border: { bottom: { style: BorderStyle.SINGLE, size: 6, color: "4A35E8", space: 6 } },
    children: [new TextRun({ text: content.team, font: F })],
  }),
];

for (const s of content.sections) {
  children.push(new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun({ text: s.heading, font: F })] }));
  for (const p of s.paragraphs) children.push(body(p));
  const fig = content.figures[s.heading];
  if (fig) {
    children.push(new Paragraph({
      alignment: AlignmentType.CENTER, spacing: { before: 120, after: 60 }, keepNext: true,
      children: [image(fig.file, fig, fig.caption)],
    }));
    children.push(new Paragraph({
      alignment: AlignmentType.CENTER, spacing: { after: 200 },
      children: [new TextRun({ text: fig.caption, font: F, italics: true, size: 20 })],
    }));
  }
}

// Screenshots: 4 per row
children.push(new Paragraph({ heading: HeadingLevel.HEADING_1, pageBreakBefore: true, children: [new TextRun({ text: "10. Screenshots", font: F })] }));
const none = { style: BorderStyle.NONE, size: 0, color: "FFFFFF" };
const noBorders = { top: none, bottom: none, left: none, right: none };
const COLS = 4, CELL = 2340;
const rows = [];
for (let i = 0; i < content.screenshots.length; i += COLS) {
  const slice = content.screenshots.slice(i, i + COLS);
  const cells = [];
  for (let c = 0; c < COLS; c++) {
    const shot = slice[c];
    cells.push(new TableCell({
      width: { size: CELL, type: WidthType.DXA }, borders: noBorders,
      margins: { top: 60, bottom: 120, left: 60, right: 60 },
      children: shot ? [
        new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 60 }, children: [image(shot.file, { width: 130 }, shot.caption)] }),
        new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ text: shot.caption, font: F, size: 18 })] }),
      ] : [new Paragraph("")],
    }));
  }
  rows.push(new TableRow({ cantSplit: true, children: cells }));
}
children.push(new Table({ width: { size: CELL * COLS, type: WidthType.DXA }, columnWidths: Array(COLS).fill(CELL), rows }));

const doc = new Document({
  creator: "Minsu Kim, Justice Plunkett",
  title: "ScamShield technical report",
  styles: {
    default: { document: { run: { font: "Arial", size: 22 } } },
    paragraphStyles: [
      { id: "Title", name: "Title", basedOn: "Normal", next: "Normal",
        run: { font: "Arial", size: 56, bold: true, color: "2A1FA8" },
        paragraph: { spacing: { before: 0, after: 60 }, keepNext: true } },
      { id: "Heading1", name: "Heading 1", basedOn: "Normal", next: "Normal", quickFormat: true,
        run: { font: "Arial", size: 28, bold: true, color: "2A1FA8" },
        paragraph: { spacing: { before: 280, after: 100 }, keepNext: true, outlineLevel: 0 } },
    ],
  },
  sections: [{
    properties: { page: { size: { width: 12240, height: 15840 }, margin: { top: 1440, right: 1440, bottom: 1440, left: 1440 } } },
    footers: { default: new Footer({ children: [new Paragraph({
      alignment: AlignmentType.CENTER,
      children: [new TextRun({ text: "ScamShield, COMP4977 term project   |   page ", font: F, size: 18 }),
                 new TextRun({ children: [PageNumber.CURRENT], font: F, size: 18 })],
    })] }) },
    children,
  }],
});

Packer.toBuffer(doc).then((buf) => {
  const out = path.join(here, "ScamShield-Technical-Report.docx");
  fs.writeFileSync(out, buf);
  console.log("wrote", out, buf.length, "bytes");
});
