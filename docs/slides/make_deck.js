// Builds ScamShield-Presentation.pptx (pptxgenjs).
// Usage: NODE_PATH=<folder with node_modules containing pptxgenjs> node make_deck.js
const path = require("path");
const pptxgen = require("pptxgenjs");
const { applyTheme } = require(process.env.APPLY_THEME || "./apply_theme.js");

const DOCS = path.resolve(__dirname, "..");
const APP = path.resolve(DOCS, "..", "ScamShield");

const THEME = {
  name: "ScamShield",
  headFontFace: "Arial",
  bodyFontFace: "Arial",
  colors: {
    dk1: "111827", lt1: "FFFFFF", dk2: "2A1FA8", lt2: "EEF2FF",
    accent1: "4A35E8", accent2: "22D3EE", accent3: "0E7490",
    accent4: "EA580C", accent5: "DC2626", accent6: "16A34A",
    hlink: "4A35E8", folHlink: "6B7280",
  },
};

const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE"; // 13.33 x 7.5 in
pres.title = "ScamShield";
pres.author = "Minsu Kim, Justice Plunkett";
pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
const C = pres.SchemeColor;

// ---------- layouts ----------
pres.defineSlideMaster({
  title: "TITLE_DARK",
  background: { color: C.text2 },
  objects: [],
  slideNumber: undefined,
  margin: 0,
});
pres.defineSlideMaster({
  title: "CONTENT",
  background: { color: C.background1 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.6, y: 0.35, w: 12.13, h: 0.95,
        fontSize: 36, bold: true, color: C.text2, align: "left", valign: "middle", margin: 0 }, text: "" } },
  ],
  slideNumber: { x: 12.2, y: 7.0, w: 0.6, h: 0.3, fontSize: 12, color: C.text1, align: "right" },
  margin: [0.5, 0.6, 0.5, 0.6],
});

const shadow = () => ({ type: "outer", color: "000000", opacity: 0.15, blur: 8, offset: 2, angle: 90 });

function circle(slide, x, y, d, label, name, fill = C.accent1) {
  slide.addShape(pres.ShapeType.ellipse, { x, y, w: d, h: d, fill: { color: fill }, line: { color: fill }, objectName: name });
  slide.addText(label, { x, y, w: d, h: d, isTextBox: true, align: "center", valign: "middle", bold: true,
    fontSize: Math.round(d * 28), color: C.background1, margin: 0, objectName: name + " label" });
}

function card(slide, x, y, w, h, name, fill = C.background2) {
  slide.addShape(pres.ShapeType.roundRect, { x, y, w, h, rectRadius: 0.12, fill: { color: fill },
    line: { color: fill }, shadow: shadow(), objectName: name });
}

const SECTION = "ScamShield";
pres.addSection({ title: SECTION });

// ---------- 1. title ----------
{
  const s = pres.addSlide({ masterName: "TITLE_DARK", sectionTitle: SECTION });
  s.addText("ScamShield", { x: 0.8, y: 2.0, w: 7.2, h: 1.2, isTextBox: true, fontSize: 60, bold: true,
    color: C.background1, margin: 0, objectName: "Title" });
  s.addText("Check a suspicious message before you click it", { x: 0.8, y: 3.3, w: 7.0, h: 1.0, isTextBox: true,
    fontSize: 24, color: C.background2, margin: 0, objectName: "Subtitle" });
  s.addText("An on-device scam detector for iOS", { x: 0.8, y: 4.4, w: 7.0, h: 0.5, isTextBox: true,
    fontSize: 18, color: C.accent2, bold: true, margin: 0, objectName: "Tagline" });
  s.addText("COMP4977 Term Project   |   Minsu Kim and Justice Plunkett", { x: 0.8, y: 6.3, w: 8.0, h: 0.4,
    isTextBox: true, fontSize: 14, color: C.background2, margin: 0, objectName: "Team" });
  s.addImage({ path: path.join(APP, "Assets.xcassets/AppIcon.appiconset/AppIcon.png"), x: 8.6, y: 1.65, w: 4.0, h: 4.0,
    altText: "ScamShield app icon: a shield with a magnifying glass", shadow: shadow(), objectName: "App icon" });
  s.addNotes("Hi, we are Minsu and Justice. ScamShield is an iOS app that checks a suspicious message for scam signs. Everything runs on the device with Apple's own AI frameworks.");
}

// ---------- 2. problem ----------
{
  const s = pres.addSlide({ masterName: "CONTENT", sectionTitle: SECTION });
  s.addText("Scam messages are built to rush you", { placeholder: "title" });
  const rows = [
    ["They look real", "Banks, delivery companies, and tax agencies are copied well."],
    ["They push you to act fast", "Click a link, share a code, or pay with gift cards."],
    ["They are hard to check", "Asking a friend is slow, and filters give no reasons."],
  ];
  rows.forEach(([h, b], i) => {
    const y = 1.8 + i * 1.6;
    circle(s, 0.6, y + 0.1, 0.7, String(i + 1), `Step ${i + 1} badge`);
    s.addText([
      { text: h, options: { bold: true, fontSize: 22, color: C.text2, breakLine: true } },
      { text: b, options: { fontSize: 16, color: C.text1 } },
    ], { x: 1.6, y, w: 5.5, h: 1.3, isTextBox: true, valign: "top", margin: 0, objectName: `Problem ${i + 1}` });
  });
  card(s, 7.6, 1.8, 5.13, 4.6, "Message card");
  s.addText("Text message", { x: 7.9, y: 2.0, w: 4.5, h: 0.4, isTextBox: true, fontSize: 14, bold: true, color: C.accent1, margin: 0, objectName: "Message label" });
  s.addText([
    { text: "URGENT:", options: { bold: true, color: C.accent5 } },
    { text: " Your bank account has been suspended. " },
    { text: "Verify your password", options: { bold: true, color: C.accent5 } },
    { text: " within 24 hours at " },
    { text: "http://bit.ly/secure-login", options: { bold: true, color: C.accent5 } },
    { text: " or it will be closed." },
  ], { x: 7.9, y: 2.5, w: 4.55, h: 2.7, isTextBox: true, fontSize: 20, color: C.text1, valign: "top", margin: 0, objectName: "Message text" });
  s.addText("Red: what a careful reader should notice", { x: 7.9, y: 5.6, w: 4.55, h: 0.5, isTextBox: true, fontSize: 14, color: C.accent5, margin: 0, objectName: "Message legend" });
  s.addNotes("People get messages like this every day. They copy trusted names, create pressure, and ask for something risky. Most of us cannot tell for sure, and a normal filter does not explain itself. The red words are what ScamShield looks for.");
}

// ---------- 3. solution ----------
{
  const s = pres.addSlide({ masterName: "CONTENT", sectionTitle: SECTION });
  s.addText("Paste it. Check it. Know what to do", { placeholder: "title" });
  const steps = [
    ["1  Input", "Paste a message or add a screenshot", "Vision reads the text from a screenshot, on the device."],
    ["2  Analysis", "Apple Intelligence reads it", "The on-device model looks for pressure, requests for money or passwords, and suspicious links."],
    ["3  Result", "A clear risk level and next steps", "Low, medium, or high, with red flags, a short reason, and what to do."],
  ];
  const W = 3.71, GAP = 0.5;
  steps.forEach(([tag, h, b], i) => {
    const x = 0.6 + i * (W + GAP);
    card(s, x, 1.7, W, 3.7, `Step card ${i + 1}`);
    s.addText(tag, { x: x + 0.3, y: 1.9, w: W - 0.6, h: 0.4, isTextBox: true, fontSize: 16, bold: true, color: C.accent1, margin: 0, objectName: `Step tag ${i + 1}` });
    s.addText(h, { x: x + 0.3, y: 2.4, w: W - 0.6, h: 0.95, isTextBox: true, fontSize: 22, bold: true, color: C.text2, valign: "top", margin: 0, objectName: `Step title ${i + 1}` });
    s.addText(b, { x: x + 0.3, y: 3.5, w: W - 0.6, h: 1.7, isTextBox: true, fontSize: 16, color: C.text1, valign: "top", margin: 0, objectName: `Step text ${i + 1}` });
    if (i < 2) s.addShape(pres.ShapeType.rightArrow, { x: x + W + 0.07, y: 3.3, w: 0.36, h: 0.4, fill: { color: C.accent1 }, line: { color: C.accent1 }, objectName: `Arrow ${i + 1}` });
  });
  ["On-device", "No account", "English and Korean"].forEach((t, i) => {
    const x = 0.6 + i * (W + GAP);
    s.addShape(pres.ShapeType.roundRect, { x, y: 5.9, w: W, h: 0.7, rectRadius: 0.35, fill: { color: C.accent1 }, line: { color: C.accent1 }, objectName: `Chip ${i + 1}` });
    s.addText(t, { x, y: 5.9, w: W, h: 0.7, isTextBox: true, align: "center", valign: "middle", fontSize: 18, bold: true, color: C.background1, margin: 0, objectName: `Chip text ${i + 1}` });
  });
  s.addNotes("The idea is simple. You give it a message, the on-device model reads it, and you get a risk level with reasons and advice. There is no account and no server, and the interface is in English and Korean.");
}

// ---------- 4. demo ----------
{
  const s = pres.addSlide({ masterName: "CONTENT", sectionTitle: SECTION });
  s.addText("Demo", { placeholder: "title" });
  const shots = [["03-check-filled.png", "Check"], ["05-result.png", "Result"], ["09-history.png", "History"]];
  shots.forEach(([f, cap], i) => {
    const x = 0.6 + i * 2.4;
    s.addImage({ path: path.join(DOCS, "screenshots", f), x, y: 1.55, w: 2.2, h: 4.78, altText: `${cap} screen of the app`, shadow: shadow(), objectName: `${cap} screenshot` });
    s.addText(cap, { x, y: 6.4, w: 2.2, h: 0.35, isTextBox: true, align: "center", fontSize: 14, color: C.text1, margin: 0, objectName: `${cap} caption` });
  });
  s.addText("Demo flow", { x: 8.1, y: 1.55, w: 4.6, h: 0.5, isTextBox: true, fontSize: 22, bold: true, color: C.text2, margin: 0, objectName: "Flow heading" });
  const flow = [
    "Paste a phishing text and check it",
    "Read the risk level, red flags, and advice",
    "Add a screenshot instead (Vision)",
    "History: filter by risk, sort by date",
    "Basic mode: the rule-based fallback",
    "Switch to the Korean interface",
  ];
  s.addText(flow.map((t, i) => ({ text: t, options: { bullet: { type: "number" }, breakLine: i < flow.length - 1, paraSpaceAfter: 8 } })),
    { x: 8.1, y: 2.15, w: 4.6, h: 4.2, isTextBox: true, fontSize: 16, color: C.text1, valign: "top", margin: 0, objectName: "Flow steps" });
  s.addNotes("Live demo. Paste the phishing message and run the check. Show the result, then add the screenshot to show Vision. Open History to filter and sort, turn on Basic mode to show the fallback, and finish in Korean.");
}

// ---------- 5. AI feature ----------
{
  const s = pres.addSlide({ masterName: "CONTENT", sectionTitle: SECTION });
  s.addText("How the AI feature works", { placeholder: "title" });
  const nodes = [
    ["Input", "Pasted text or a screenshot"],
    ["Vision", "Reads the text on the device"],
    ["Foundation Models", "Structured analysis with @Generable"],
    ["Result", "Risk level, red flags, advice"],
  ];
  const W = 2.6, GAP = 0.577;
  nodes.forEach(([h, b], i) => {
    const x = 0.6 + i * (W + GAP);
    card(s, x, 1.6, W, 1.7, `Node ${i + 1}`, i === 2 ? C.accent1 : C.background2);
    s.addText(h, { x: x + 0.2, y: 1.75, w: W - 0.4, h: 0.5, isTextBox: true, fontSize: 18, bold: true, color: i === 2 ? C.background1 : C.text2, margin: 0, objectName: `Node title ${i + 1}` });
    s.addText(b, { x: x + 0.2, y: 2.3, w: W - 0.4, h: 0.9, isTextBox: true, fontSize: 14, color: i === 2 ? C.background1 : C.text1, valign: "top", margin: 0, objectName: `Node text ${i + 1}` });
    if (i < 3) s.addShape(pres.ShapeType.rightArrow, { x: x + W + 0.1, y: 2.28, w: 0.37, h: 0.4, fill: { color: C.accent1 }, line: { color: C.accent1 }, objectName: `Flow arrow ${i + 1}` });
  });
  card(s, 0.6, 3.6, 12.13, 1.15, "Fallback band", C.background2);
  circle(s, 0.85, 3.88, 0.6, "!", "Fallback badge", C.accent4);
  s.addText([
    { text: "Fallback  ", options: { bold: true, color: C.text2 } },
    { text: "If Apple Intelligence is unavailable, refuses the message, or fails, a rule-based check runs and the result says so." },
  ], { x: 1.75, y: 3.7, w: 10.8, h: 0.95, isTextBox: true, fontSize: 16, color: C.text1, valign: "middle", margin: 0, objectName: "Fallback text" });
  card(s, 0.6, 5.05, 5.95, 1.7, "Model card");
  s.addText([
    { text: "Model", options: { bold: true, fontSize: 18, color: C.text2, breakLine: true } },
    { text: "Apple's built-in on-device Foundation Model. No custom model is trained or bundled.", options: { fontSize: 16 } },
  ], { x: 0.85, y: 5.15, w: 5.45, h: 1.5, isTextBox: true, color: C.text1, valign: "top", margin: 0, objectName: "Model text" });
  card(s, 6.78, 5.05, 5.95, 1.7, "Why card");
  s.addText([
    { text: "Why it fits", options: { bold: true, fontSize: 18, color: C.text2, breakLine: true } },
    { text: "It judges tone and intent, not only keywords. Output is typed Swift. Messages stay on the device.", options: { fontSize: 16 } },
  ], { x: 7.03, y: 5.15, w: 5.45, h: 1.5, isTextBox: true, color: C.text1, valign: "top", margin: 0, objectName: "Why text" });
  s.addNotes("This is the AI workflow. The input is text or a screenshot. For a screenshot, Vision reads the text. Then the on-device Foundation Model returns a typed analysis: risk level, red flags, explanation, and advice. If the model is unavailable or refuses, a simple rule-based check takes over and the app tells the user.");
}

// ---------- 6. architecture ----------
{
  const s = pres.addSlide({ masterName: "CONTENT", sectionTitle: SECTION });
  s.addText("Architecture", { placeholder: "title" });
  s.addImage({ path: path.join(DOCS, "architecture.png"), x: 0.6, y: 1.5, w: 6.39, h: 5.4,
    altText: "Architecture diagram: SwiftUI views, view model, services, and Apple frameworks", objectName: "Architecture diagram" });
  const pts = [
    "MVVM, in the layout of the course samples",
    "One NavigationStack connects five screens",
    "Each view has its own file and a #Preview",
    "The app and Siri Shortcuts share one analyzer",
    "Results are stored locally with SwiftData",
  ];
  s.addText(pts.map((t, i) => ({ text: t, options: { bullet: true, breakLine: i < pts.length - 1, paraSpaceAfter: 12 } })),
    { x: 7.5, y: 1.8, w: 5.2, h: 4.4, isTextBox: true, fontSize: 18, color: C.text1, valign: "top", margin: 0, objectName: "Architecture points" });
  s.addNotes("The structure follows the course: Models, ViewModels, Views, and Services. The view model coordinates Vision, the analyzer, and SwiftData. The Siri shortcut uses the same analyzer and storage, so behavior is the same everywhere.");
}

// ---------- 7. lessons learned ----------
{
  const s = pres.addSlide({ masterName: "CONTENT", sectionTitle: SECTION });
  s.addText("Lessons learned", { placeholder: "title" });
  const items = [
    ["Where the instructions go matters", "As session instructions, scam messages were blocked by the safety filter (0 of 4). In the prompt, 4 of 4 worked."],
    ["The first call can fail", "The first analysis after launch sometimes errors, so the app retries once before it uses the fallback."],
    ["Check what the model returns", "Safe messages came back with empty list items. The app cleans the output before showing it."],
    ["Small tests catch big surprises", "The keyword \"irs\" matched inside \"first\". A unit test now prevents it. We wrote 17 unit tests and 2 UI tests."],
  ];
  items.forEach(([h, b], i) => {
    const x = 0.6 + (i % 2) * 6.23, y = 1.6 + Math.floor(i / 2) * 2.6;
    card(s, x, y, 5.9, 2.3, `Lesson card ${i + 1}`);
    circle(s, x + 0.25, y + 0.25, 0.55, String(i + 1), `Lesson badge ${i + 1}`);
    s.addText(h, { x: x + 1.0, y: y + 0.25, w: 4.7, h: 0.55, isTextBox: true, fontSize: 18, bold: true, color: C.text2, valign: "middle", margin: 0, objectName: `Lesson title ${i + 1}` });
    s.addText(b, { x: x + 0.3, y: y + 0.95, w: 5.3, h: 1.25, isTextBox: true, fontSize: 16, color: C.text1, valign: "top", margin: 0, objectName: `Lesson text ${i + 1}` });
  });
  s.addNotes("Four things we learned by testing the real model. First, the same instructions worked in the prompt but were rejected as session instructions. Second, the first call can fail, so we retry once. Third, the model sometimes returns empty items. Fourth, simple unit tests found a keyword bug.");
}

// ---------- 8. limits and next ----------
{
  const s = pres.addSlide({ masterName: "CONTENT", sectionTitle: SECTION });
  s.addText("Limits and next steps", { placeholder: "title" });
  const cols = [
    ["Limitations", "!", C.accent4, [
      "No scam check is 100% accurate",
      "The safety filter still declines some threats (5 of our 6 samples were analyzed)",
      "The rule-based fallback is much weaker",
      "A check takes about 2 to 6 seconds",
      "Tested in the Simulator only",
    ]],
    ["Next steps", "+", C.accent6, [
      "Voicemail audio with the Speech framework",
      "A Create ML classifier for the fallback",
      "A Share Extension for Messages",
      "Let users mark a result as wrong",
    ]],
  ];
  cols.forEach(([h, sym, color, list], i) => {
    const x = 0.6 + i * 6.23;
    card(s, x, 1.6, 5.9, 5.1, `${h} card`);
    circle(s, x + 0.3, 1.85, 0.6, sym, `${h} badge`, color);
    s.addText(h, { x: x + 1.1, y: 1.85, w: 4.5, h: 0.6, isTextBox: true, fontSize: 22, bold: true, color: C.text2, valign: "middle", margin: 0, objectName: `${h} heading` });
    s.addText(list.map((t, j) => ({ text: t, options: { bullet: true, breakLine: j < list.length - 1, paraSpaceAfter: 10 } })),
      { x: x + 0.3, y: 2.75, w: 5.3, h: 3.8, isTextBox: true, fontSize: 16, color: C.text1, valign: "top", margin: 0, objectName: `${h} list` });
  });
  s.addNotes("ScamShield is advice, not a guarantee. The safety filter still declines some messages with threats, and the fallback is much simpler than the model. We tested in the Simulator only. Next we would add voicemail transcription, a trained classifier for the fallback, and a Share Extension.");
}

// ---------- 9. questions ----------
{
  const s = pres.addSlide({ masterName: "TITLE_DARK", sectionTitle: SECTION });
  s.addText("Questions?", { x: 0.8, y: 2.4, w: 7.2, h: 1.3, isTextBox: true, fontSize: 60, bold: true, color: C.background1, margin: 0, objectName: "Title" });
  s.addText("ScamShield: check it before you click it", { x: 0.8, y: 3.9, w: 7.2, h: 0.6, isTextBox: true, fontSize: 22, color: C.accent2, margin: 0, objectName: "Closing line" });
  s.addText("Minsu Kim and Justice Plunkett", { x: 0.8, y: 6.3, w: 7.0, h: 0.4, isTextBox: true, fontSize: 14, color: C.background2, margin: 0, objectName: "Team" });
  s.addImage({ path: path.join(APP, "Assets.xcassets/AppIcon.appiconset/AppIcon.png"), x: 8.6, y: 1.65, w: 4.0, h: 4.0,
    altText: "ScamShield app icon", shadow: shadow(), objectName: "App icon" });
  s.addNotes("Thank you. We are happy to take questions or run another message through the app.");
}

(async () => {
  const out = path.join(__dirname, "ScamShield-Presentation.pptx");
  await pres.writeFile({ fileName: out });
  await applyTheme(out, THEME);
  console.log("wrote", out);
})();
