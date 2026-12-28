const {onCall, HttpsError} = require("firebase-functions/v2/https");
const {initializeApp} = require("firebase-admin/app");
const {getDatabase} = require("firebase-admin/database");

initializeApp();

const allowed = new Set(["chat", "summarize", "translate", "grammar", "pdfSummary", "pdfQuestion", "coin"]);
const instructions = {
  chat: "You are a helpful, accurate assistant. Keep answers clear and concise.",
  summarize: "Summarize the supplied text into a short overview and key bullet points. Do not invent facts.",
  translate: "Translate the supplied text to Urdu if it is English, otherwise to English. Preserve meaning and formatting.",
  grammar: "Correct grammar, spelling, and clarity. Return only the improved text.",
  pdfSummary: "Summarize only the document text supplied. Identify key dates, terms, and obligations. Clearly say when information is absent.",
  pdfQuestion: "Answer only from the supplied document excerpt. Quote a short relevant passage when possible. If absent, say so. Do not invent a page number.",
  coin: "Identify only the photographed coin and ignore any app UI, labels, hands, or background. The user may provide only one side. Treat the image(s) as evidence for identification, and describe both obverse and reverse only when known; clearly prefix any unobserved side description with 'Likely:' and state that it was inferred, not seen. Never claim an inferred side is a photo or a verified design. Read visible script, numerals, symbols, dates, portraits, landmarks, and mint marks carefully. Do not infer a country or denomination from color or appearance alone. Return only JSON string fields: name,country,year,denomination,metal,composition,weight,diameter,shape,edge,mint,obverse,reverse,estimatedValue,about,notes,confidence. If a field is not genuinely readable, use 'Unknown' instead of guessing. Market value must be labeled a rough estimate, not a verified live price."
};

exports.aiRequest = onCall(
    {region: "us-central1", enforceAppCheck: true, maxInstances: 10, memory: "256MiB"},
    async (request) => {
      if (!request.auth) throw new HttpsError("unauthenticated", "Sign in is required.");
      const {kind, prompt, context, imageBase64, backImageBase64, imageSide} = request.data || {};
      if (!allowed.has(kind) || typeof prompt !== "string" || !prompt.trim() || prompt.length > 20000) {
        throw new HttpsError("invalid-argument", "Invalid AI request.");
      }
      if (context !== undefined && (typeof context !== "string" || context.length > 12000)) {
        throw new HttpsError("invalid-argument", "Context is too long.");
      }
      if (imageBase64 !== undefined && (kind !== "coin" || typeof imageBase64 !== "string" || imageBase64.length > 6000000 || !/^[A-Za-z0-9+/=]+$/.test(imageBase64))) {
        throw new HttpsError("invalid-argument", "Invalid image.");
      }
      if (kind === "coin" && !imageBase64 && !backImageBase64) throw new HttpsError("invalid-argument", "At least one coin image is required.");
      if (imageSide !== undefined && (kind !== "coin" || !["front", "back"].includes(imageSide))) throw new HttpsError("invalid-argument", "Invalid coin image side.");
      if (backImageBase64 !== undefined && (kind !== "coin" || typeof backImageBase64 !== "string" || backImageBase64.length > 6000000 || !/^[A-Za-z0-9+/=]+$/.test(backImageBase64))) throw new HttpsError("invalid-argument", "Invalid second image.");

      const today = new Date().toISOString().slice(0, 10);
      const quota = getDatabase().ref("quota").child(request.auth.uid).child(today);
      const transaction = await quota.transaction((value) => {
        const count = Number(value || 0);
        return count >= 100 ? undefined : count + 1;
      });
      if (!transaction.committed) throw new HttpsError("resource-exhausted", "Daily AI request limit reached.");

      // Server secret
      const secretSnapshot = await getDatabase().ref("AIChat bot").get();
      const apiKey = secretSnapshot.val();
      if (typeof apiKey !== "string" || !apiKey.startsWith("sk-")) {
        throw new HttpsError("failed-precondition", "AI service is not configured.");
      }

      const side = imageSide === "back" ? "back (reverse)" : "front (obverse)";
      const userContent = [{type: "text", text: String(context ? context + "\n\n" : "") + (kind === "coin" ? `The first supplied coin image shows the ${side}.${backImageBase64 ? " The second image shows the back (reverse)." : " No second side photo was supplied."}\n` : "") + prompt}];
      if (imageBase64) userContent.push({type: "image_url", image_url: {url: "data:image/jpeg;base64," + imageBase64, detail: kind === "coin" ? "high" : "low"}});
      if (backImageBase64) userContent.push({type: "image_url", image_url: {url: "data:image/jpeg;base64," + backImageBase64, detail: "high"}});
      const response = await fetch("https://api.openai.com/v1/chat/completions", {
        method: "POST",
        headers: {"Authorization": "Bearer " + apiKey, "Content-Type": "application/json"},
        body: JSON.stringify({
          model: "gpt-4.1-nano",
          messages: [{role: "system", content: instructions[kind]}, {role: "user", content: userContent}],
          max_completion_tokens: kind === "coin" ? 450 : 650,
          temperature: 0.2
        }),
        signal: AbortSignal.timeout(55000)
      });
      const body = await response.json();
      if (!response.ok) {
        throw new HttpsError("unavailable", "AI provider request failed.", {status: response.status});
      }
      const text = body?.choices?.[0]?.message?.content;
      if (typeof text !== "string" || !text.trim()) throw new HttpsError("internal", "Empty AI response.");
      return {text, model: body.model || "gpt-4.1-nano"};
    }
);
