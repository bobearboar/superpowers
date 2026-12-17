# Proje Talimatları (Claude Code + Codex)

Bu dosya iki ajanın ortak talimat kaynağıdır. Codex bu dosyayı doğrudan okur.
Claude Code ise `CLAUDE.md` üzerinden bu dosyayı içe aktarır. Kuralları
yalnızca burada değiştir.

## Proje

- Amaç: <!-- TODO: Projenin ne yaptığını bir iki cümleyle yaz -->
- Dil / framework: <!-- TODO: örn. TypeScript + React, Python + FastAPI -->
- Ana klasörler: <!-- TODO: örn. src/ kaynak, tests/ testler -->

## Komutlar

<!-- TODO: Kendi projenin komutlarıyla değiştir -->
- Kurulum: `npm install`
- Test: `npm test`
- Lint: `npm run lint`
- Build: `npm run build`

Commit atmadan önce test ve lint komutlarını çalıştır. Başarısız test varken
"bitti" deme.

## Roller

| Ajan        | Ana görev                                              |
|-------------|--------------------------------------------------------|
| Claude Code | Tasarım, plan yazma, mimari kararlar, code review      |
| Codex       | Plandaki görevleri uygulama, testleri yazma ve geçirme |

Roller esnektir. İnsan ortak başka bir görev verirse ona uy.

## Birlikte çalışma kuralları

1. **Ayrı branch.** Her ajan kendi branch'inde veya worktree'sinde çalışır:
   - Claude Code: `claude/<konu>`
   - Codex: `codex/<konu>`
   `main` branch'ine doğrudan commit atma.
2. **Aynı dosyaya aynı anda dokunma.** Görev başlamadan önce
   `docs/handoff/HANDOFF.md` dosyasına bak. Başka ajanın "devam ediyor"
   işaretli görevinin dosyalarını değiştirme.
3. **Devir teslim dosyayla yapılır.** Ajanlar birbirinin sohbetini göremez.
   Bilgi şu dosyalardan geçer:
   - Tasarım: `docs/superpowers/specs/YYYY-MM-DD-<konu>-design.md`
   - Plan: `docs/superpowers/plans/YYYY-MM-DD-<konu>.md`
   - Durum panosu: `docs/handoff/HANDOFF.md`
4. **Görev bitince panoyu güncelle.** Durumu, branch'i, son commit'i ve
   açık soruları `HANDOFF.md` içine yaz.
5. **Planın dışına çıkma.** Plan yanlış veya eksikse kodu değiştirmeden önce
   `HANDOFF.md` içindeki "Açık sorular" bölümüne yaz ve dur.
6. **Review'de kanıt iste.** Diğer ajanın işini incelerken testleri kendin
   çalıştır. Bulguyu `dosya:satır` ile yaz.

## Kod stili

<!-- TODO: Projenin stil kurallarını yaz -->
- Küçük, tek amaçlı commit'ler at.
- Yeni davranış için önce test yaz.
