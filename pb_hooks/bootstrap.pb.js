// Ensure an initial published legal agreement exists on server boot.

onBootstrap((e) => {
  e.next();

  try {
    const existing = e.app.findRecordsByFilter(
      "legal_agreements",
      "status = 'published'",
      "",
      1,
      0
    );
    if (existing.length > 0) return;

    const rec = new Record(e.app.findCollectionByNameOrId("legal_agreements"));
    rec.set("version", "1.0");
    rec.set(
      "content",
      "Пользовательское соглашение платформы «Гуляй Город» (Новокузнецк). Используя приложение, вы соглашаетесь с правилами прохождения маршрутов и программы лояльности."
    );
    rec.set("status", "published");
    rec.set("published_at", new Date().toISOString());
    e.app.save(rec);
    console.log("[gulyai] Seeded default published legal_agreements v1.0");
  } catch (err) {
    console.log("[gulyai] Bootstrap legal_agreements check skipped:", err);
  }
});
