# Claude Code Sohbet Özeti (Codex'e devir)

Tarih: 2026-12-17
Repo: `bobearboar/superpowers`, branch `claude/keen-ramanujan-mnlbfo`

## Kullanıcının hedefi

Claude Code ve Codex'i aynı proje üzerinde birlikte, birbirinin işini
bozmadan çalıştırmak.

## Kararlaştırılan yöntem

1. **Ortak talimat:** Kurallar yalnızca `AGENTS.md` içinde tutulur. Codex onu
   doğrudan okur. `CLAUDE.md` tek satırdır (`@AGENTS.md`).
2. **Roller:** Claude Code tasarım, plan ve review yapar. Codex plandaki
   görevleri uygular. Çapraz review yapılır: biri yazar, diğeri inceler.
3. **İzolasyon:** Her ajan kendi branch'inde veya worktree'sinde çalışır
   (`claude/<konu>`, `codex/<konu>`). İki ajan aynı dosyalara aynı anda
   dokunmaz.
4. **Devir teslim dosyayla yapılır:**
   - Tasarım: `docs/superpowers/specs/`
   - Plan: `docs/superpowers/plans/`
   - Durum panosu: `docs/handoff/HANDOFF.md`
5. **Superpowers plugin'i** iki araçta da kurulu olur. Böylece aynı skill'ler
   ve aynı plan formatı kullanılır.
6. **Merge kararını** kullanıcı verir.

## Yapılan iş

`claude-codex-kit/` klasörü oluşturuldu, test edildi ve push edildi:

- `templates/AGENTS.md`: Ortak kurallar. Proje bilgisi için TODO alanları var.
- `templates/CLAUDE.md`: `@AGENTS.md`
- `templates/docs/handoff/HANDOFF.md`: Görev tablosu, review notları, açık
  sorular, günlük.
- `install.sh <proje-yolu>`: Kiti bir projeye kurar. Var olan dosyaların
  üzerine yazmaz.
- `agent-worktree.sh <claude|codex> <konu>`: Ajana ayrı worktree ve branch
  açar.
- `PROMPTS.md`: Her adım için hazır prompt'lar.
- `README.md`: Kurulum ve günlük akış.

## Açık konular

- Kitin kurulacağı hedef proje henüz belli değil.
- Hedef projede `AGENTS.md` içindeki TODO'lar (amaç, dil, test ve build
  komutları) doldurulmalı.
- Kit, kullanıcının fork'unda kalır. Upstream `obra/superpowers` reposuna PR
  açılmayacak, çünkü repo kuralları projeye özel eklemeleri kabul etmiyor.
