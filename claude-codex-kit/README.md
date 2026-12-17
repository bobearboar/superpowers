# Claude Code + Codex Ortak Çalışma Kiti

Claude Code ve Codex'i aynı projede, birbirinin işini bozmadan çalıştırmak için
hazır dosyalar.

## Ne kurar

| Dosya | İşe yarar |
|-------|-----------|
| `AGENTS.md` | İki ajanın ortak kuralları. Codex bunu doğrudan okur. |
| `CLAUDE.md` | Tek satır: `@AGENTS.md`. Claude Code aynı kuralları okur. |
| `docs/handoff/HANDOFF.md` | Durum panosu. Kim neyi yapıyor, ne bitti, açık sorular. |
| `docs/superpowers/specs/`, `plans/` | Tasarım ve plan dosyaları. Superpowers skill'leri buraya yazar. |
| `agent-worktree.sh` | Her ajana ayrı klasör ve branch açar. |

`PROMPTS.md` her adım için hazır prompt'ları içerir.

## Kurulum

### 1. Superpowers'ı iki araca da kur

Claude Code içinde:

```
/plugin install superpowers@claude-plugins-official
```

Codex CLI içinde `/plugins` yaz, `superpowers` ara, `Install Plugin` seç.
Codex App'te: kenar çubuğunda Plugins, Coding bölümünde Superpowers, `+`.

### 2. Kiti projene kur

```bash
git clone -b claude/keen-ramanujan-mnlbfo https://github.com/bobearboar/superpowers.git /tmp/superpowers-kit
```

```bash
/tmp/superpowers-kit/claude-codex-kit/install.sh /proje/yolu
```

Script var olan dosyaların üzerine yazmaz. Var olan `CLAUDE.md` dosyasının
yalnızca başına `@AGENTS.md` satırını ekler.

### 3. AGENTS.md'yi doldur

`AGENTS.md` içindeki `TODO` satırlarını projene göre doldur: amaç, dil,
test ve build komutları. En önemli kısım test komutlarıdır.

İstersen bunu Claude Code'a yaptır:

```
AGENTS.md içindeki TODO'ları bu projenin koduna bakarak doldur.
```

### 4. Commit at

```bash
git add AGENTS.md CLAUDE.md docs agent-worktree.sh && git commit -m "Claude Code + Codex ortak çalışma kurulumu"
```

## Günlük akış

1. **Claude Code — tasarım ve plan.** Ana klasörde çalışır. Plan dosyasını
   yazar ve `HANDOFF.md` görev tablosunu doldurur.
2. **Codex — uygulama.** Kendi worktree'sinde çalışır:

   ```bash
   ./agent-worktree.sh codex login
   ```

   ```bash
   cd ../<proje>-codex-login && codex
   ```

3. **Claude Code — review.** `codex/login` branch'ini inceler, notları
   `HANDOFF.md` içine yazar.
4. **Codex — düzeltme.** Notları düzeltir.
5. **Sen — merge.** Testler geçince branch'i birleştirirsin.

Her adımın prompt'u `PROMPTS.md` içinde.

## Paralel çalışma

İki ajan aynı anda farklı görevlerde çalışabilir:

```bash
./agent-worktree.sh claude api
```

```bash
./agent-worktree.sh codex ui
```

Kural: iki görev aynı dosyalara dokunmamalı. `HANDOFF.md` içindeki
"Dokunulan dosyalar" sütunu bunu kontrol etmek içindir.

## Bulutta çalıştırma

Claude Code web ve Codex cloud ikisi de GitHub'a branch push eder.
Yerel worktree yerine her ajana ayrı branch ver (`claude/<konu>`,
`codex/<konu>`). Review ve merge PR üzerinden yapılır. `HANDOFF.md`
güncellemeleri de commit ile taşınır.

## Sık sorunlar

- **İki ajan aynı dosyayı değiştirdi.** Birini merge et, diğer branch'te
  `git merge main` çalıştır. Çakışmayı o branch'in ajanına çözdür.
- **Codex plandan saptı.** Planı daha küçük görevlere böl. Her görevde
  dosya yolu ve test komutu açık yazsın.
- **Claude Code kodu kendisi düzeltti.** Review prompt'unda "kodu kendin
  düzeltme" satırını bırak.
