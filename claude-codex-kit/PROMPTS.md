# Kopyala-Yapıştır Prompt'lar

`<konu>` ve `<plan-dosyası>` kısımlarını kendi değerlerinle değiştir.

## 1. Tasarım — Claude Code

```
<özelliği anlat>. Önce brainstorming yap, tasarımı
docs/superpowers/specs/ altına yaz ve commit at. Kod yazma.
```

## 2. Plan — Claude Code

```
Onaylanan tasarıma göre writing-plans ile bir uygulama planı yaz.
Her görev tek başına uygulanabilir olsun, hangi dosyalara dokunduğunu ve
hangi testle doğrulanacağını yazsın. Ardından docs/handoff/HANDOFF.md
içindeki görev tablosunu doldur: uygulama görevlerinin sahibi Codex olsun.
Commit at.
```

## 3. Uygulama — Codex

Codex'i `./agent-worktree.sh codex <konu>` ile açılan klasörde başlat.

```
AGENTS.md ve docs/handoff/HANDOFF.md dosyalarını oku.
<plan-dosyası> içindeki sahibi Codex olan görevleri sırayla uygula.
Her görev için: önce test yaz, sonra kodu yaz, testleri çalıştır, commit at,
HANDOFF.md'de durumu "review bekliyor" yap ve commit hash'ini yaz.
Plan belirsizse dur ve soruyu HANDOFF.md "Açık sorular" bölümüne yaz.
```

## 4. Review — Claude Code

```
codex/<konu> branch'ini <plan-dosyası> ile karşılaştırarak review et.
Testleri kendin çalıştır. Bulguları dosya:satır formatında
docs/handoff/HANDOFF.md "Review notları" bölümüne [Claude→Codex] etiketiyle
yaz. Sorun olan görevleri "düzeltme", temiz olanları "bitti" yap. Kodu
kendin düzeltme.
```

## 5. Düzeltme — Codex

```
docs/handoff/HANDOFF.md içindeki [Claude→Codex] review notlarını düzelt.
Katılmadığın not varsa düzeltme; gerekçeni notun altına yaz.
Testleri çalıştır, commit at, durumları güncelle.
```

## 6. Ters yön review — Codex (isteğe bağlı)

Claude Code'un yazdığı kodu Codex'e inceletmek için:

```
claude/<konu> branch'ini review et. Testleri çalıştır. Bulguları
dosya:satır formatında HANDOFF.md "Review notları" bölümüne
[Codex→Claude] etiketiyle yaz. Kodu değiştirme.
```

## 7. Birleştirme — sen

Bütün görevler "bitti" olunca branch'i ana branch'e merge et veya PR aç.
Merge kararını ajana bırakma.
