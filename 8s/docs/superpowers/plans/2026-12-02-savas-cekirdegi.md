> **Geçersiz:** Bu plan C#/Unity içindi. Platform web teknolojisi olarak değişti; yeni plan `2026-12-02-8s-oyun-tasarimi-design.md` belgesinden yazılacak.

# 8's Savaş Kuralları Çekirdeği Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Tasarım belgesindeki savaş kurallarını (temel tur, 4 güç türü, 4 kahraman pasifi, 30 kart, Holy/Corrupted ve bedeller) ekransız, testlerle doğrulanmış bir C# kural motoru olarak kurmak.

**Architecture:** `EightS.Core` adlı bir sınıf kütüphanesi. Bir savaşın bütün durumunu `CombatState` tutar, tur akışını ve kart oynamayı `Combat` yönetir. Kartlar veri olarak tanımlanır (`CardDef`) ve her kartın etkisi, Holy/Corrupted ile büyüyen ana sayıyı okuyan bir fonksiyondur. Arayüz, harita ve motor yoktur; ileride Unity ya da Godot bu kütüphaneyi doğrudan kullanır.

**Tech Stack:** C# 9, .NET Standard 2.1 (çekirdek, Unity/Godot uyumu için), .NET 8 SDK, xUnit (yalnızca test projesinde).

**Spec:** `8s/docs/superpowers/specs/2026-12-02-kahramanlar-ve-holy-corrupted-design.md`

## Global Constraints

- Çekirdek proje `netstandard2.1`, `LangVersion 9.0`, `Nullable enable`. Çekirdekte hiçbir NuGet bağımlılığı yok.
- `record` ve `init` kullanılmaz (netstandard2.1'de `IsExternalInit` yok).
- Kod tanımlayıcıları İngilizce. Kartların görünen adları, spec'teki Türkçe yazılışlarıyla birebir aynı.
- Her tur **3 mana**, **5 kart**. Kullanılmayan mana yanar (Mana kahramanı hariç).
- Holy: ana sayı **×1,5, yukarı yuvarla**. Corrupted: ana sayı **×2**. Ana sayı **1** ise Holy **2**, Corrupted **3**.
- Ana sayısı olmayan kart: Holy maliyet **−1**, Corrupted maliyet **−2** (en az 0). X kartların maliyeti değişmez.
- Kan bedeli **3 can**. Mühür: sonraki tur **1 eksik mana**. Kışkırtma: düşman saldırıları **+1** (birikir). Lanet: çekme destesine oynanamaz bir kart.
- Zayıflık: düşman hasarı **%25 az** (aşağı yuvarla). Birikim üst sınırı **10**.
- Fiziksel ve Zihinsel hasar ile Zehir kartlarının doğrudan vuruşu kalkana takılır. Void hasarı ve biriken Zehir takılmaz.
- Tüm komutlar `8s/` klasöründe çalışır.

**Sözlük (kod ↔ spec):** Block=Kalkan, Poison=Zehir, WeakTurns=Zayıflık, Stun=Sersemlik, Hidden=Gizli, Ambush=Pusu, Reserve=Birikim, Exhaust=Boşluğa Düşer, Price=Bedel (Curse=Lanet, Seal=Mühür, Blood=Kan, Provoke=Kışkırtma), Riposte=Karşılık, Echo=Yankı, Retain=Sakla. Kahramanlar: Defender=Savunmacı, Striker=Çok Saldıran, Shadow=Gölge, Mana=Mana.

## Spec'te olmayan, planın verdiği kararlar

1. Oyuncunun canı **70** (spec bunu geliştiriciye bırakıyor). Elde en fazla **10** kart; fazlası çekilmez. Çekme destesi biterse atılanlar karıştırılıp yeni çekme destesi olur.
2. Tek düşmanlı savaş. Düşmanın hamleleri sırayla dönen bir listedir: **Attack** (hasar × vuruş sayısı) ve **Block**. Düşmanın kalkanı kendi turunun başında sıfırlanır.
3. **Kalkan Darbesi**'nin ana sayısı **100** (yüzde): normalde Kalkanın %100'ü, Holy %150, Corrupted %200 kadar hasar verir. Spec'teki kural uygulansaydı 1 manalık bu kartın Corrupted hali (0 mana + bedel), Holy halinden (0 mana) kötü olurdu.
4. **Gizli** en geç bir sonraki oyuncu turunun **sonunda** biter. Spec yalnızca "sonraki turda ilk saldırıda biter" diyor; bu haliyle oyuncu hiç saldırmayıp sonsuza kadar gizli kalabilirdi. Pusu, gizliyken yapılan ilk saldırıya uygulanır (gizlenilen turda yapılsa bile).
5. Spec'te bedeli verilmemiş kahraman kartlarının Corrupted bedeli, kahramana göre sabittir: Savunmacı **Kışkırtma**, Çok Saldıran **Kan**, Gölge **Kışkırtma**, Mana **Mühür**. Bu, spec §9.5'teki örneklerle uyumlu.
6. Bedel, kartın etkisinden **sonra** ve oynama başına **bir kez** ödenir (Yankı ile tekrar edilse bile).
7. Zayıflık ve Kışkırtma birlikteyse: `(hasar + Kışkırtma) × 3 / 4`, aşağı yuvarlanır.
8. Zehirli Diken ve Zehir Sür doğrudan hasar vermez, bu yüzden "saldırı" sayılmaz (Pusu ve Zehirli Uç tetiklenmez).
9. Başlangıç destesindeki 4 kahraman kartı, spec §7'deki 4 örnek karttır.

## Review Focus

1. **Savaş bir oynamanın ortasında biterse** (düşman çok vuruşun ortasında ölür, Kan bedeli oyuncuyu öldürür): kalan vuruşlar durur, sonuç doğru yazılır, sonraki `Play` hata fırlatır, çökme olmaz. → Task 3, 4, 7.
2. **Seçimli kartlar boş ya da yetersiz yığınla oynanırsa** (boş elle Ayıkla, 3'ten az kartla Ara, boş atılanlarla Geri Çağır): eldeki kadarıyla çalışır, çökmez. → Task 5.
3. **X kart 0 manayla oynanırsa:** X=0 olur, vuruş olmaz, çökmez. → Task 9.
4. **Üst üste Mühür:** tur başı mana 0'ın altına inmez. → Task 4.
5. **Gizli'yi kötüye kullanmak** (gizlenip hiç saldırmamak): gizlilik en geç sonraki turun sonunda biter. → Task 8.

---

### Task 1: Proje iskeleti ve Holy/Corrupted hesapları

**Files:**
- Create: `8s/EightS.sln`, `8s/src/EightS.Core/EightS.Core.csproj`, `8s/tests/EightS.Core.Tests/EightS.Core.Tests.csproj`
- Create: `8s/src/EightS.Core/Cards/Enums.cs`, `Cards/CardDef.cs`, `Cards/CardInstance.cs`, `Cards/Blessings.cs`
- Create: `8s/src/EightS.Core/Combat/CombatState.cs` (boş sınıf, Task 2 doldurur)
- Test: `8s/tests/EightS.Core.Tests/Cards/BlessingsTests.cs`

**Interfaces:**
- Produces:
```csharp
public enum PowerType { None, Physical, Poison, Void, Mental }
public enum CardKind { Attack, Skill, Curse }
public enum Hero { Defender, Striker, Shadow, Mana }
public enum Blessing { None, Holy, Corrupted }
public enum Price { None, Curse, Seal, Blood, Provoke }

public sealed class CardDef {
    public const int X = -1;
    public CardDef(string id, string name, Hero? owner, CardKind kind, PowerType type,
                   int cost, int? main, Price corruptedPrice, bool exhaust,
                   Action<CombatState, CardInstance> effect);
    // Aynı adlı salt-okunur property'ler. owner == null → beyaz kart.
}
public sealed class CardInstance {
    public CardInstance(CardDef def, Blessing blessing = Blessing.None);
    public CardDef Def { get; } public Blessing Blessing { get; }
    public string Id => Def.Id;
    public bool IsX { get; }      // Def.Cost == CardDef.X
    public int Cost { get; }      // X kartta CardDef.X
    public int? Main { get; }
    public Price Price { get; }   // yalnızca Corrupted'da Def.CorruptedPrice, yoksa None
    public CardInstance Upgrade(Blessing to); // yeni örnek döner
}
public static class Blessings {
    public static int Main(int baseMain, Blessing b);
    public static int Cost(int baseCost, bool hasMain, Blessing b);
}
```

- [ ] **Step 1: Araçları kur ve iskeleti oluştur**

```bash
apt-get install -y dotnet-sdk-8.0
cd 8s && dotnet new sln -n EightS
dotnet new classlib -n EightS.Core -o src/EightS.Core -f netstandard2.1
dotnet new xunit -n EightS.Core.Tests -o tests/EightS.Core.Tests -f net8.0
dotnet sln add src/EightS.Core tests/EightS.Core.Tests
dotnet add tests/EightS.Core.Tests reference src/EightS.Core
```
`EightS.Core.csproj` içine `<LangVersion>9.0</LangVersion>` ve `<Nullable>enable</Nullable>` ekle. Şablonun ürettiği `Class1.cs` ve `UnitTest1.cs` dosyalarını sil.

- [ ] **Step 2: Failing testleri yaz**

```csharp
[Theory]
[InlineData(2, 3, 4)] [InlineData(4, 6, 8)] [InlineData(5, 8, 10)]
[InlineData(6, 9, 12)] [InlineData(7, 11, 14)] [InlineData(30, 45, 60)]
[InlineData(1, 2, 3)]
public void Main_HolyRoundsUp_CorruptedDoubles_OneIsSpecial(int b, int holy, int corr) {
    Assert.Equal(b, Blessings.Main(b, Blessing.None));
    Assert.Equal(holy, Blessings.Main(b, Blessing.Holy));
    Assert.Equal(corr, Blessings.Main(b, Blessing.Corrupted));
}

[Theory]
[InlineData(3, 2, 1)] [InlineData(2, 1, 0)] [InlineData(1, 0, 0)] [InlineData(0, 0, 0)]
public void Cost_WithoutMain_DropsByOneAndTwo_MinZero(int c, int holy, int corr) {
    Assert.Equal(holy, Blessings.Cost(c, hasMain: false, Blessing.Holy));
    Assert.Equal(corr, Blessings.Cost(c, hasMain: false, Blessing.Corrupted));
}

[Fact] public void Cost_WithMain_IsUnchanged()
    => Assert.Equal(2, Blessings.Cost(2, hasMain: true, Blessing.Corrupted));

// Yardımcı: Def(int cost, int? main, Price p, CardKind k = Skill) → no-op etkili CardDef
[Fact] public void Corrupted_CarriesPrice_HolyDoesNot() {
    var d = Def(1, 6, Price.Blood);
    Assert.Equal(Price.Blood, new CardInstance(d).Upgrade(Blessing.Corrupted).Price);
    Assert.Equal(Price.None, new CardInstance(d).Upgrade(Blessing.Holy).Price);
    Assert.Equal(Price.None, new CardInstance(d).Price);
}
[Fact] public void XCard_KeepsXCost()
    => Assert.Equal(CardDef.X, new CardInstance(Def(CardDef.X, 4, Price.Seal)).Upgrade(Blessing.Holy).Cost);
[Fact] public void Upgrade_Twice_Throws()
    => Assert.Throws<InvalidOperationException>(() =>
        new CardInstance(Def(1, 6, Price.Blood)).Upgrade(Blessing.Holy).Upgrade(Blessing.Corrupted));
[Fact] public void Upgrade_Curse_Throws()
    => Assert.Throws<InvalidOperationException>(() =>
        new CardInstance(Def(0, null, Price.None, CardKind.Curse)).Upgrade(Blessing.Holy));
[Fact] public void Upgrade_ToNone_Throws()
    => Assert.Throws<InvalidOperationException>(() => new CardInstance(Def(1, 6, Price.Blood)).Upgrade(Blessing.None));
```

- [ ] **Step 3: Testlerin derlenmediğini/başarısız olduğunu gör**

Run: `dotnet test --filter FullyQualifiedName~BlessingsTests`
Expected: FAIL (tipler tanımlı değil)

- [ ] **Step 4: Enums, CardDef, CardInstance, Blessings ve boş `CombatState` yaz**

`Blessings.Main`: yukarı yuvarlama için `(b * 3 + 1) / 2` (pozitif tamsayılar için ×1,5 tavan). `CardInstance` X kartta `Cost` olarak `CardDef.X` döner; `Main` ve `Cost` değerlerini kurucuda `Blessings` ile hesaplar.

- [ ] **Step 5: Testleri geçir**

Run: `dotnet test --filter FullyQualifiedName~BlessingsTests`
Expected: PASS

- [ ] **Step 6: Commit**

```bash
git add 8s && git commit -m "feat(8s): scaffold core and Holy/Corrupted math"
```

---

### Task 2: Tur iskeleti ve kart oynama

**Files:**
- Modify: `8s/src/EightS.Core/Combat/CombatState.cs`
- Create: `Combat/Player.cs`, `Combat/Enemy.cs`, `Combat/Intent.cs`, `Combat/IChoiceProvider.cs`, `Combat/CombatRules.cs`, `Combat/Combat.cs`
- Test: `8s/tests/EightS.Core.Tests/TestKit.cs`, `Combat/TurnTests.cs`

**Interfaces:**
- Consumes: Task 1'in tipleri.
- Produces:
```csharp
public static class CombatRules {
    public const int StartMana = 3, DrawPerTurn = 5, HandLimit = 10, PlayerMaxHp = 70,
                     ReserveCap = 10, BloodCost = 3;
}
public enum CombatOutcome { Ongoing, Won, Lost }
public enum IntentKind { Attack, Block }
public sealed class Intent {
    public IntentKind Kind { get; } public int Amount { get; } public int Hits { get; }
    public static Intent Attack(int damage, int hits = 1);
    public static Intent Block(int amount);
}
public sealed class Enemy {
    public Enemy(string name, int maxHp, IReadOnlyList<Intent> intents);
    public string Name { get; } public int MaxHp { get; }
    public int Hp, Block, Poison, WeakTurns, ProvokeStacks;   // public alanlar
    public bool Stunned, StunnedLastTurn;
    public Intent CurrentIntent { get; }
    public void AdvanceIntent();                              // listeyi döngüsel gezer
}
public sealed class Player {
    public Player(Hero hero, int maxHp, int hp);
    public Hero Hero { get; } public int MaxHp { get; }
    public int Hp, Block, Mana, Reserve, ExtraManaPerTurn, PendingSeal,
               RiposteDamage, RetainCount, EchoCharges, HiddenOnTurn;
    public bool Hidden, AmbushReady;
}
public interface IChoiceProvider {
    // options içinden en fazla count kart döner
    IReadOnlyList<CardInstance> Choose(IReadOnlyList<CardInstance> options, int count);
}
public sealed class FirstChoices : IChoiceProvider { }        // ilk min(count, n) kartı seçer
public sealed class CombatState {
    public Player Player { get; } public Enemy Enemy { get; }
    public List<CardInstance> DrawPile { get; }               // [0] = en üst
    public List<CardInstance> Hand { get; }
    public List<CardInstance> DiscardPile { get; }
    public List<CardInstance> ExhaustPile { get; }
    public IChoiceProvider Choices { get; } public Random Rng { get; }
    public int Turn { get; internal set; }                    // ilk oyuncu turu = 1
    public int LastX { get; internal set; }
    public int AttackMultiplier { get; internal set; } = 1;
    public CombatOutcome Outcome { get; internal set; }
    public void Draw(int n);
    public void GainMana(int n);
    public void GainBlock(int n);
    public void Heal(int n);                                  // MaxHp'yi aşmaz
    public void LoseHp(int n);                                // kalkanı yok sayar; Hp<=0 → Lost
}
public sealed class Combat {
    public Combat(Hero hero, IReadOnlyList<CardInstance> deck, Enemy enemy,
                  IChoiceProvider? choices = null, int seed = 0, bool shuffle = true,
                  int playerHp = CombatRules.PlayerMaxHp);
    public CombatState State { get; }
    public CombatOutcome Outcome { get; }
    public void Start();
    public bool CanPlay(CardInstance card);
    public void Play(CardInstance card);                      // !CanPlay → InvalidOperationException
    public void EndTurn();
}
```
- Test yardımcıları (test projesi, sonraki task'lar genişletir):
```csharp
static class TestKit {
    public static Enemy Dummy(int hp = 100, params Intent[] intents); // intents boşsa [Intent.Block(0)]
    public static Combat Start(Hero hero, Enemy enemy, params CardInstance[] deckTopFirst);
    public static Combat Start(Hero hero, Enemy enemy, IChoiceProvider choices, params CardInstance[] deckTopFirst);
    // shuffle: false, seed: 0, Start() çağrılmış olarak döner
    public static CardInstance InHand(this Combat c, string id);      // elde o id'li ilk kart
}
static class TestCards {
    public static CardInstance Filler(int cost = 1, bool exhaust = false); // id "filler", no-op
    public static CardInstance[] Many(int n);                              // n adet Filler
    public static CardInstance XCard();                                    // id "xcard", no-op
}
```

**Kart oynama sırası (`Play`)** — sonraki task'lar köşeli parantezli yerlere ekleme yapar:
1. `Outcome == Ongoing`, kart elde, `Kind != Curse`, ve X değilse `Cost <= Mana + Reserve` olmalı.
2. Bedeli öde: X kartta `LastX = Mana + Reserve`, ikisi de 0 olur. Değilse önce `Mana`, sonra `Reserve` harcanır.
3. Kartı elden çıkar.
4. [Task 8: Pusu çarpanı] Etkiyi çalıştır `Def.Effect(State, card)` [Task 5: Yankı varsa iki kez].
5. [Task 4: Corrupted bedeli]
6. `Def.Exhaust` ise `ExhaustPile`, değilse `DiscardPile`.
7. [Task 8: gizliliğin bitişi]

**Tur sonu (`EndTurn`):**
1. [Task 9: Birikim] `Mana = 0`.
2. [Task 5: Sakla] Eldeki kartlar `DiscardPile`'a.
3. [Task 8: gizlilik süresi]
4. [Task 3: düşman turu]
5. `Outcome == Ongoing` ise oyuncu turunu başlat: `Turn++`; `Block = 0` [Task 6]; `Mana = max(0, StartMana + ExtraManaPerTurn − PendingSeal)`; `PendingSeal = 0`; `Draw(DrawPerTurn)`.

`Start()`: `shuffle` ise desteyi `Rng` ile karıştır, çekme destesine koy, oyuncu turunu başlat (`Turn` = 1). Verilen `deck` listesi asla değişmez.

`Draw(n)`: her kart için: el 10 ise dur; çekme destesi boşsa atılanları `Rng` ile karıştırıp çekme destesi yap; ikisi de boşsa dur.

- [ ] **Step 1: Failing testleri yaz**

```csharp
[Fact] public void Start_DrawsFive_GivesThreeMana() {
    var c = TestKit.Start(Hero.Defender, TestKit.Dummy(), TestCards.Many(7));
    Assert.Equal(5, c.State.Hand.Count); Assert.Equal(2, c.State.DrawPile.Count);
    Assert.Equal(3, c.State.Player.Mana); Assert.Equal(1, c.State.Turn);
}
[Fact] public void Draw_ReshufflesDiscard_WhenDrawPileRunsOut() {
    var c = TestKit.Start(Hero.Defender, TestKit.Dummy(), TestCards.Many(7));
    c.EndTurn();
    Assert.Equal(5, c.State.Hand.Count); Assert.Equal(2, c.State.DrawPile.Count);
    Assert.Empty(c.State.DiscardPile);
}
[Fact] public void Draw_StopsAtHandLimit() {
    var c = TestKit.Start(Hero.Defender, TestKit.Dummy(), TestCards.Many(30));
    c.State.Draw(20); Assert.Equal(10, c.State.Hand.Count);
}
[Fact] public void Draw_BothPilesEmpty_DoesNotThrow() {
    var c = TestKit.Start(Hero.Defender, TestKit.Dummy(), TestCards.Many(3));
    c.State.Draw(5); Assert.Equal(3, c.State.Hand.Count);
}
[Fact] public void Play_PaysCost_Discards() {
    var c = TestKit.Start(Hero.Defender, TestKit.Dummy(), TestCards.Many(5));
    c.Play(c.State.Hand[0]);
    Assert.Equal(2, c.State.Player.Mana); Assert.Single(c.State.DiscardPile);
}
[Fact] public void Play_ExhaustCard_GoesToExhaustPile() {
    var c = TestKit.Start(Hero.Defender, TestKit.Dummy(), TestCards.Filler(exhaust: true));
    c.Play(c.State.Hand[0]);
    Assert.Single(c.State.ExhaustPile); Assert.Empty(c.State.DiscardPile);
}
[Fact] public void Play_TooExpensive_Throws() {
    var c = TestKit.Start(Hero.Defender, TestKit.Dummy(), TestCards.Filler(cost: 4));
    Assert.False(c.CanPlay(c.State.Hand[0]));
    Assert.Throws<InvalidOperationException>(() => c.Play(c.State.Hand[0]));
}
[Fact] public void Play_XCard_SpendsAllMana() {
    var c = TestKit.Start(Hero.Defender, TestKit.Dummy(), TestCards.XCard());
    c.Play(c.State.Hand[0]);
    Assert.Equal(3, c.State.LastX); Assert.Equal(0, c.State.Player.Mana);
}
[Fact] public void EndTurn_UnusedManaIsLost() {
    var c = TestKit.Start(Hero.Defender, TestKit.Dummy(), TestCards.Many(10));
    c.EndTurn();
    Assert.Equal(3, c.State.Player.Mana); Assert.Equal(0, c.State.Player.Reserve);
}
[Fact] public void Start_DoesNotMutateDeck() {
    var deck = TestCards.Many(7);
    var c = new Combat(Hero.Defender, deck, TestKit.Dummy(), seed: 1); c.Start();
    Assert.Equal(7, deck.Length);
}
```

- [ ] **Step 2: Başarısız olduğunu gör**

Run: `dotnet test --filter FullyQualifiedName~TurnTests`
Expected: FAIL (tipler tanımlı değil)

- [ ] **Step 3: Interfaces bloğundaki tipleri ve yukarıdaki oynama/tur sırasını yaz.** Düşman turu bu task'ta boş bir `RunEnemyTurn()` metodudur.

- [ ] **Step 4: Testleri geçir**

Run: `dotnet test`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add 8s && git commit -m "feat(8s): turn skeleton, piles and card play"
```

---

### Task 3: Hasar, düşman turu ve durum etkileri

**Files:**
- Modify: `8s/src/EightS.Core/Combat/CombatState.cs`, `Combat/Combat.cs`
- Modify: `8s/tests/EightS.Core.Tests/TestKit.cs` (TestCards'a `Hit`, `Block`)
- Test: `8s/tests/EightS.Core.Tests/Combat/DamageTests.cs`

**Interfaces:**
- Consumes: Task 2.
- Produces (`CombatState`):
```csharp
public void HitEnemy(int damage, PowerType type); // bir vuruş
public void ApplyPoison(int n);
public void ApplyWeak(int turns);                 // süreler toplanır
public void ApplyStun();                          // Stunned=true, StunnedLastTurn ise etkisiz
```
- Test yardımcıları: `TestCards.Hit(int dmg, PowerType t = PowerType.Physical, int cost = 1, Price price = Price.None)` (Kind Attack, id "hit"), `TestCards.Block(int n, int cost = 1, Price price = Price.None)` (Kind Skill, id "block").

**Kurallar:**
- `HitEnemy`: `Outcome != Ongoing` ise hiçbir şey yapma. `damage *= AttackMultiplier`. Tür Void değilse önce düşmanın `Block`'u emer. Kalanı `Hp`'den düşer. [Task 7: Zehirli Uç]. `Hp <= 0` → `Won`.
- Düşman turu (sırayla): `Enemy.Block = 0` → Zehir: `Hp -= Poison`, `Poison = max(0, Poison − 1)`, `Hp <= 0` → `Won` ve tur biter → `Stunned` ise hamle atlanır (`Stunned = false`, `StunnedLastTurn = true`), değilse hamle yapılır (`StunnedLastTurn = false`) → `AdvanceIntent()` → `WeakTurns = max(0, WeakTurns − 1)`.
- Düşman saldırısı, her vuruş için: [Task 8: gizliyse ıska] `dmg = (Amount + ProvokeStacks)`; `WeakTurns > 0` ise `dmg = dmg * 3 / 4`. Oyuncunun kalkanı emer, kalanı `Hp`'den düşer. [Task 6: Karşılık]. `Hp <= 0` → `Lost`, kalan vuruşlar durur.

- [ ] **Step 1: Failing testleri yaz**

```csharp
[Fact] public void Physical_IsReducedByEnemyBlock() {
    var c = TestKit.Start(Hero.Defender, TestKit.Dummy(), TestCards.Hit(8));
    c.State.Enemy.Block = 5; c.Play(c.State.Hand[0]);
    Assert.Equal(0, c.State.Enemy.Block); Assert.Equal(97, c.State.Enemy.Hp);
}
[Fact] public void Void_IgnoresEnemyBlock() {
    var c = TestKit.Start(Hero.Defender, TestKit.Dummy(), TestCards.Hit(8, PowerType.Void));
    c.State.Enemy.Block = 5; c.Play(c.State.Hand[0]);
    Assert.Equal(5, c.State.Enemy.Block); Assert.Equal(92, c.State.Enemy.Hp);
}
[Theory] [InlineData(PowerType.Mental)] [InlineData(PowerType.Poison)]
public void MentalAndPoisonDirectHits_AreBlocked(PowerType t) {
    var c = TestKit.Start(Hero.Defender, TestKit.Dummy(), TestCards.Hit(8, t));
    c.State.Enemy.Block = 5; c.Play(c.State.Hand[0]);
    Assert.Equal(97, c.State.Enemy.Hp);
}
[Fact] public void EnemyAttack_HitsBlockThenHp_EachHitSeparately() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy(100, Intent.Attack(6, hits: 2)));
    c.State.Player.Block = 8; c.EndTurn();
    Assert.Equal(66, c.State.Player.Hp);
}
[Fact] public void Poison_TicksAtEnemyTurnStart_ThenDropsByOne() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy());
    c.State.ApplyPoison(4); c.EndTurn();
    Assert.Equal(96, c.State.Enemy.Hp); Assert.Equal(3, c.State.Enemy.Poison);
}
[Fact] public void Poison_KillsEnemyBeforeItAttacks() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy(3, Intent.Attack(50)));
    c.State.ApplyPoison(4); c.EndTurn();
    Assert.Equal(CombatOutcome.Won, c.Outcome); Assert.Equal(70, c.State.Player.Hp);
}
[Fact] public void EnemyBlock_LastsUntilItsNextTurn() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy(100, Intent.Block(7), Intent.Attack(0)));
    c.EndTurn(); Assert.Equal(7, c.State.Enemy.Block);
    c.EndTurn(); Assert.Equal(0, c.State.Enemy.Block);
}
[Fact] public void Weak_CutsEnemyDamageByAQuarter_RoundedDown() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy(100, Intent.Attack(10)));
    c.State.ApplyWeak(2); c.EndTurn();
    Assert.Equal(63, c.State.Player.Hp); Assert.Equal(1, c.State.Enemy.WeakTurns);
}
[Fact] public void Stun_SkipsMove_AndCannotChain() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy(100, Intent.Attack(10)));
    c.State.ApplyStun(); c.EndTurn(); Assert.Equal(70, c.State.Player.Hp);
    c.State.ApplyStun(); Assert.False(c.State.Enemy.Stunned);
    c.EndTurn(); Assert.Equal(60, c.State.Player.Hp);
}
[Fact] public void ProvokeThenWeak_Order() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy(100, Intent.Attack(10)));
    c.State.Enemy.ProvokeStacks = 2; c.State.ApplyWeak(1); c.EndTurn();
    Assert.Equal(61, c.State.Player.Hp);                       // (10+2)*3/4 = 9
}
[Fact] public void Won_StopsFurtherPlays() {                   // Review Focus 1
    var c = TestKit.Start(Hero.Defender, TestKit.Dummy(5), TestCards.Hit(8), TestCards.Hit(8));
    c.Play(c.State.Hand[0]);
    Assert.Equal(CombatOutcome.Won, c.Outcome);
    Assert.Throws<InvalidOperationException>(() => c.Play(c.State.Hand[0]));
}
[Fact] public void Lost_WhenPlayerHpReachesZero() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy(100, Intent.Attack(80)));
    c.EndTurn(); Assert.Equal(CombatOutcome.Lost, c.Outcome);
}
[Fact] public void PlayerBlock_ResetsAtTurnStart() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy());
    c.State.GainBlock(5); c.EndTurn(); Assert.Equal(0, c.State.Player.Block);
}
[Fact] public void Heal_CapsAtMax_LoseHpIgnoresBlock() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy());
    c.State.Player.Block = 10; c.State.LoseHp(5); Assert.Equal(65, c.State.Player.Hp);
    c.State.Heal(20); Assert.Equal(70, c.State.Player.Hp);
}
```

- [ ] **Step 2: Başarısız olduğunu gör** — Run: `dotnet test --filter FullyQualifiedName~DamageTests` · Expected: FAIL
- [ ] **Step 3: Kuralları `CombatState` ve `Combat.RunEnemyTurn` içinde yaz.**
- [ ] **Step 4: Tüm testleri geçir** — Run: `dotnet test` · Expected: PASS
- [ ] **Step 5: Commit** — `git add 8s && git commit -m "feat(8s): damage types, enemy turn, poison/weak/stun"`

---

### Task 4: Corrupted bedelleri ve Lanet kartı

**Files:**
- Create: `8s/src/EightS.Core/Cards/Catalog/CurseCard.cs`
- Modify: `8s/src/EightS.Core/Combat/Combat.cs` (oynama sırası adım 5)
- Test: `8s/tests/EightS.Core.Tests/Combat/PriceTests.cs`

**Interfaces:**
- Produces: `public static class CurseCard { public static CardDef Def { get; } }` → id `"lanet"`, ad `"Lanet"`, `CardKind.Curse`, maliyet 0, ana sayı yok, etki yok.
- Bedel uygulaması (`card.Price`'a göre): Blood → `LoseHp(BloodCost)`. Seal → `Player.PendingSeal++`. Provoke → `Enemy.ProvokeStacks++`. Curse → `new CardInstance(CurseCard.Def)` çekme destesine `Rng.Next(0, DrawPile.Count + 1)` konumunda eklenir.

- [ ] **Step 1: Failing testleri yaz**

```csharp
static CardInstance Corrupt(CardInstance c) => c.Upgrade(Blessing.Corrupted);

[Fact] public void Blood_CostsThreeHp_IgnoringBlock_AfterEffect() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy(), Corrupt(TestCards.Block(5, price: Price.Blood)));
    c.Play(c.State.Hand[0]);
    Assert.Equal(10, c.State.Player.Block); Assert.Equal(67, c.State.Player.Hp);
}
[Fact] public void Blood_CanKillThePlayer() {                  // Review Focus 1
    var deck = new[] { Corrupt(TestCards.Block(5, price: Price.Blood)) };
    var c = new Combat(Hero.Striker, deck, TestKit.Dummy(), shuffle: false, playerHp: 3); c.Start();
    c.Play(c.State.Hand[0]); Assert.Equal(CombatOutcome.Lost, c.Outcome);
}
[Fact] public void Seal_NextTurnStartsWithOneLessMana() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy(), Corrupt(TestCards.Block(5, cost: 0, price: Price.Seal)));
    c.Play(c.State.Hand[0]); c.EndTurn(); Assert.Equal(2, c.State.Player.Mana);
}
[Fact] public void Seals_NeverPushManaBelowZero() {             // Review Focus 4
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy());
    c.State.Player.PendingSeal = 4; c.EndTurn(); Assert.Equal(0, c.State.Player.Mana);
}
[Fact] public void Provoke_StacksOnEnemy() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy(), Corrupt(TestCards.Block(5, price: Price.Provoke)));
    c.Play(c.State.Hand[0]); Assert.Equal(1, c.State.Enemy.ProvokeStacks);
}
[Fact] public void Curse_ShufflesUnplayableLanetIntoDrawPile_NotIntoDeck() {
    var deck = new[] { Corrupt(TestCards.Block(5, price: Price.Curse)) }.Concat(TestCards.Many(6)).ToArray();
    var c = new Combat(Hero.Striker, deck, TestKit.Dummy(), shuffle: false); c.Start();
    c.Play(c.InHand("block"));
    Assert.Contains(c.State.DrawPile, x => x.Id == "lanet"); Assert.Equal(7, deck.Length);
}
[Fact] public void Lanet_IsUnplayable_AndDiscardedAtEndOfTurn() {
    var deck = new[] { new CardInstance(CurseCard.Def) }.Concat(TestCards.Many(10)).ToArray();
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy(), deck);
    Assert.False(c.CanPlay(c.InHand("lanet")));
    c.EndTurn(); Assert.Contains(c.State.DiscardPile, x => x.Id == "lanet");
}
[Fact] public void HolyAndPlainCards_PayNothing() {
    var c = TestKit.Start(Hero.Striker, TestKit.Dummy(), TestCards.Block(5, price: Price.Blood).Upgrade(Blessing.Holy));
    c.Play(c.State.Hand[0]); Assert.Equal(70, c.State.Player.Hp);
}
```

- [ ] **Step 2: Başarısız olduğunu gör** — Run: `dotnet test --filter FullyQualifiedName~PriceTests` · Expected: FAIL
- [ ] **Step 3: `CurseCard` ve bedel adımını yaz.** Bedel, savaş bittiyse (`Outcome != Ongoing`) uygulanmaz.
- [ ] **Step 4: Tüm testleri geçir** — Run: `dotnet test` · Expected: PASS
- [ ] **Step 5: Commit** — `git add 8s && git commit -m "feat(8s): Corrupted prices and Lanet card"`

---

### Task 5: Ortak (beyaz) kart havuzu, Sakla ve Yankı

**Files:**
- Create: `8s/src/EightS.Core/Cards/Catalog/WhiteCards.cs`, `Cards/Catalog/Catalog.cs`
- Modify: `8s/src/EightS.Core/Combat/Combat.cs` (Yankı: oynama adımı 4; Sakla: tur sonu adımı 2)
- Modify: `8s/tests/EightS.Core.Tests/TestKit.cs` (`C(...)`, `ScriptedChoices`)
- Test: `8s/tests/EightS.Core.Tests/Cards/WhiteCardTests.cs`

**Interfaces:**
- Produces:
```csharp
public static class WhiteCards { public static IReadOnlyList<CardDef> All { get; } }
public static class Catalog {
    public static IReadOnlyList<CardDef> All { get; }  // şimdilik WhiteCards.All; hero task'ları ekler
    public static CardDef Get(string id);              // yoksa KeyNotFoundException
}
```
- Test yardımcıları: `TestKit.C(string id, Blessing b = Blessing.None)` → `Catalog.Get(id)`'den örnek (Upgrade ile). `ScriptedChoices(params string[] ids)`: her `Choose` çağrısında sıradaki id'leri seçenekler arasından seçer.
- Yankı: kart oynanırken `EchoCharges > 0`, kart X değil ve `Cost <= 1` ise etki iki kez çalışır ve `EchoCharges--`. Tur sonunda `EchoCharges = 0`.
- Sakla: tur sonunda `RetainCount > 0` ise `Choices.Choose(elde Curse olmayan kartlar, RetainCount)` ile seçilenler elde kalır; `RetainCount = 0`.

**Kartlar** (id · ad · tür · maliyet · ana sayı · etki · bedel). Hepsi `owner: null`. Etkiler ana sayı olarak `card.Main` okur.

| id | Ad | Kind / Type | Mal. | Ana | Etki | Bedel |
|---|---|---|---|---|---|---|
| hazirlik | Hazırlık | Skill | 1 | 2 | `Draw(Main)` | Curse |
| nefes | Nefes | Skill, Exhaust | 0 | 1 | `GainMana(Main)` | Blood |
| sakla | Sakla | Skill | 1 | 1 | `RetainCount += Main` | Blood |
| ayikla | Ayıkla | Skill | 1 | 1 | Elden `Main` kart seç → `ExhaustPile`; `Draw(1)` | Provoke |
| ara | Ara | Skill | 1 | 3 | Çekme destesinin üstteki `Main` kartından 1'ini seç → ele; diğerleri aynı sırayla üstte kalır | Curse |
| geri_cagir | Geri Çağır | Skill | 1 | 1 | `DiscardPile`'dan `Main` kart seç → ele | Seal |
| yanki | Yankı | Skill | 2 | 1 | `EchoCharges += Main` | Curse |
| hazir_ol | Hazır Ol | Skill | 1 | 4 | `GainBlock(Main)`; `Draw(1)` | Seal |
| ilk_yardim | İlk Yardım | Skill, Exhaust | 1 | 4 | `Heal(Main)` | Provoke |
| vurus | Vuruş | Attack / Physical | 1 | 6 | `HitEnemy(Main, Physical)` | Blood |
| siper | Siper | Skill | 1 | 5 | `GainBlock(Main)` | Curse |
| zehirli_diken | Zehirli Diken | Skill / Poison | 1 | 3 | `ApplyPoison(Main)` | Blood |
| sarsma | Sarsma | Attack / Mental | 1 | 1 | `HitEnemy(3, Mental)`; `ApplyWeak(Main)` | Provoke |
| bosluk_kivilcimi | Boşluk Kıvılcımı | Attack / Void, Exhaust | 2 | 7 | `HitEnemy(Main, Void)` | Seal |

- [ ] **Step 1: Failing testleri yaz**

Değer tablosu testi (Task 6–9 aynı Theory'yi kendi kartlarıyla tekrarlar; `main = -1` → ana sayı yok, `cost = -1` → X):
```csharp
[Theory]
[InlineData("hazirlik", 1, 2, 3, 4, 1, 1, Price.Curse)]
[InlineData("nefes", 0, 1, 2, 3, 0, 0, Price.Blood)]
[InlineData("sakla", 1, 1, 2, 3, 1, 1, Price.Blood)]
[InlineData("ayikla", 1, 1, 2, 3, 1, 1, Price.Provoke)]
[InlineData("ara", 1, 3, 5, 6, 1, 1, Price.Curse)]
[InlineData("geri_cagir", 1, 1, 2, 3, 1, 1, Price.Seal)]
[InlineData("yanki", 2, 1, 2, 3, 2, 2, Price.Curse)]
[InlineData("hazir_ol", 1, 4, 6, 8, 1, 1, Price.Seal)]
[InlineData("ilk_yardim", 1, 4, 6, 8, 1, 1, Price.Provoke)]
[InlineData("vurus", 1, 6, 9, 12, 1, 1, Price.Blood)]
[InlineData("siper", 1, 5, 8, 10, 1, 1, Price.Curse)]
[InlineData("zehirli_diken", 1, 3, 5, 6, 1, 1, Price.Blood)]
[InlineData("sarsma", 1, 1, 2, 3, 1, 1, Price.Provoke)]
[InlineData("bosluk_kivilcimi", 2, 7, 11, 14, 2, 2, Price.Seal)]
public void Values(string id, int cost, int main, int hMain, int cMain, int hCost, int cCost, Price price) {
    int? M(int v) => v == -1 ? (int?)null : v;
    Assert.Equal(cost, TestKit.C(id).Cost);          Assert.Equal(M(main), TestKit.C(id).Main);
    Assert.Equal(M(hMain), TestKit.C(id, Blessing.Holy).Main);
    Assert.Equal(M(cMain), TestKit.C(id, Blessing.Corrupted).Main);
    Assert.Equal(hCost, TestKit.C(id, Blessing.Holy).Cost);
    Assert.Equal(cCost, TestKit.C(id, Blessing.Corrupted).Cost);
    Assert.Equal(price, TestKit.C(id, Blessing.Corrupted).Price);
}
```
Davranış testleri (her biri `TestKit.Start(Hero.Defender, TestKit.Dummy(), ...)` ile, çekme destesi gerektiğinde `TestCards.Many` ile doldurulur):
```csharp
Hazirlik_DrawsTwo                  // el: 5 − 1 + 2 = 6
Hazirlik_Corrupted_DrawsFour_ThenAddsLanet   // el 8; DrawPile'da "lanet"
Nefes_GivesMana_AndExhausts        // Mana 4; ExhaustPile'da "nefes"
Sakla_KeepsChosenCardThroughEndTurn          // ScriptedChoices("vurus"): 2. turda el 6, "vurus" elde
Ayikla_ExhaustsChosen_DrawsOne
Ayikla_EmptyHand_DoesNotThrow                // Review Focus 2: el yalnız Ayıkla iken
Ayikla_CanRemoveLanet                        // spec §8.3: ScriptedChoices("lanet") → Lanet ExhaustPile'da
Ara_TakesChosenFromTopThree_RestStayInOrder  // çekme destesinin üstü vurus, siper, nefes; ScriptedChoices("siper")
                                             // → siper elde; DrawPile[0] = vurus, DrawPile[1] = nefes
Ara_WithFewerThanThreeCards_LooksAtWhatExists  // Review Focus 2: çekme destesinde 1 kart
GeriCagir_ReturnsChosenFromDiscard
GeriCagir_EmptyDiscard_DoesNothing           // Review Focus 2
Yanki_NextCheapCardResolvesTwice             // Yankı + Vuruş → düşman −12; EchoCharges 0
Yanki_SkipsTwoCostCards_KeepsCharge          // Mana 5 ile: Yankı + Boşluk Kıvılcımı → −7; sonra Vuruş → −12
Yanki_ChargesExpireAtEndOfTurn
Yanki_CorruptedPricePaidOnce                 // Yankı + Corrupted Vuruş → −24, oyuncu Hp 67
HazirOl_FourBlock_DrawsOne
IlkYardim_HealsFour_CapsAtMax_Exhausts
BosslukKivilcimi_SevenVoid_IgnoresBlock_Exhausts
Sarsma_ThreeMental_OneWeak_HolyTwoWeak       // Holy: hasar yine 3, Zayıflık 2
ZehirliDiken_ThreePoison_IsNotAnAttack       // Kind == Skill
```

- [ ] **Step 2: Başarısız olduğunu gör** — Run: `dotnet test --filter FullyQualifiedName~WhiteCardTests` · Expected: FAIL
- [ ] **Step 3: `WhiteCards`, `Catalog`, Yankı ve Sakla'yı yaz.**
- [ ] **Step 4: Tüm testleri geçir** — Run: `dotnet test` · Expected: PASS
- [ ] **Step 5: Commit** — `git add 8s && git commit -m "feat(8s): white card pool with Sakla and Yankı"`

---

### Task 6: Savunmacı — Sağlam Duruş ve Karşılık

**Files:**
- Create: `8s/src/EightS.Core/Cards/Catalog/DefenderCards.cs`
- Modify: `Cards/Catalog/Catalog.cs` (All'a ekle), `Combat/Combat.cs` (tur başı kalkan), `Combat/CombatState.cs` (Karşılık)
- Test: `8s/tests/EightS.Core.Tests/Heroes/DefenderTests.cs`

**Interfaces:**
- Produces: `public static class DefenderCards { public static IReadOnlyList<CardDef> All { get; } }`
- Sağlam Duruş: oyuncu turu başında `Hero == Defender` ise `Block = Block / 2`, değilse `Block = 0`. Ayrıca her kahramanda `RiposteDamage = 0`.
- Karşılık: düşman vuruşu `dmg > 0` iken kalkan tarafından tamamen emildiyse ve `RiposteDamage > 0` ise `HitEnemy(RiposteDamage, Physical)`.

| id | Ad | Kind / Type | Mal. | Ana | Etki |
|---|---|---|---|---|---|
| siperlen | Siperlen | Skill | 1 | 6 | `GainBlock(Main)` |
| kalkan_darbesi | Kalkan Darbesi | Attack / Physical | 1 | 100 | `HitEnemy(Block * Main / 100, Physical)`; kalkan harcanmaz |
| karsilik | Karşılık | Skill | 2 | 5 | `RiposteDamage += Main` |
| demir_duvar | Demir Duvar | Skill | 2 | 12 | `GainBlock(Main)` |

Hepsi `owner: Hero.Defender`, bedel `Provoke`.

- [ ] **Step 1: Failing testleri yaz**

Değer Theory'si (Task 5 biçimiyle): `siperlen 1,6,9,12,1,1` · `kalkan_darbesi 1,100,150,200,1,1` · `karsilik 2,5,8,10,2,2` · `demir_duvar 2,12,18,24,2,2` · hepsi `Price.Provoke`.
```csharp
SaglamDurus_KeepsHalfBlock_RoundedDown          // Block 13 → EndTurn → 6
OtherHeroes_LoseAllBlock                        // Striker: 13 → 0
KalkanDarbesi_DealsCurrentBlock_DoesNotSpendIt  // Block 10 → düşman −10, Block 10
KalkanDarbesi_HolyFifteen_CorruptedTwenty       // Block 10 → −15 / −20 (+ ProvokeStacks 1)
Karsilik_RipostesEveryFullyBlockedHit           // Block 10, Attack(4, hits:2) → düşman −10, oyuncu Hp 70
Karsilik_PartiallyBlockedHit_NoRiposte          // Block 5, Attack(4, hits:2) → düşman −5
Karsilik_ExpiresAtNextTurnStart                 // RiposteDamage 0
Siperlen_Six_DemirDuvar_Twelve
```

- [ ] **Step 2: Başarısız olduğunu gör** — Run: `dotnet test --filter FullyQualifiedName~DefenderTests` · Expected: FAIL
- [ ] **Step 3: Kartları, pasifi ve Karşılık'ı yaz.**
- [ ] **Step 4: Tüm testleri geçir** — Run: `dotnet test` · Expected: PASS
- [ ] **Step 5: Commit** — `git add 8s && git commit -m "feat(8s): Savunmacı hero"`

---

### Task 7: Çok Saldıran — Zehirli Uç

**Files:**
- Create: `8s/src/EightS.Core/Cards/Catalog/StrikerCards.cs`
- Modify: `Cards/Catalog/Catalog.cs`, `Combat/CombatState.cs` (`HitEnemy`)
- Test: `8s/tests/EightS.Core.Tests/Heroes/StrikerTests.cs`

**Interfaces:**
- Produces: `public static class StrikerCards { public static IReadOnlyList<CardDef> All { get; } }`
- Zehirli Uç: `HitEnemy` içinde, hasar uygulandıktan sonra ve `Won` kontrolünden önce, `Hero == Striker` ise `Enemy.Poison += 1` (vuruş tamamen bloklansa bile).
- Çok vuruşlu kartlar her vuruştan önce `Outcome == Ongoing` kontrol eder.

| id | Ad | Kind / Type | Mal. | Ana | Etki |
|---|---|---|---|---|---|
| hizli_kesik | Hızlı Kesik | Attack / Poison | 0 | 2 | `HitEnemy(Main, Poison)` |
| bicak_yagmuru | Bıçak Yağmuru | Attack / Poison | 1 | 2 | 3 kez `HitEnemy(Main, Poison)` |
| zehir_sur | Zehir Sür | Skill / Poison | 1 | 4 | `ApplyPoison(Main)` |
| son_damla | Son Damla | Attack / Poison | 2 | — | `HitEnemy(Enemy.Poison, Poison)`; sonra `Enemy.Poison = 0` |

Hepsi `owner: Hero.Striker`, bedel `Blood`.

- [ ] **Step 1: Failing testleri yaz**

Değer Theory'si: `hizli_kesik 0,2,3,4,0,0` · `bicak_yagmuru 1,2,3,4,1,1` · `zehir_sur 1,4,6,8,1,1` · `son_damla 2,-1,-1,-1,1,0` · hepsi `Price.Blood`.
```csharp
BicakYagmuru_SixDamage_ThreePoison
BlockedHits_StillAddPoison                     // düşman Block 4 → Hp −2, Poison 3
Skills_DoNotAddPoison                          // Zehir Sür → Poison 4
SonDamla_DealsPoison_ThenClears                // Poison 7 → Hp −7, Poison 0
PassiveIsStrikerOnly                           // Savunmacı Vuruş oynar → Poison 0
WhiteAttack_AlsoAddsPoison                     // Çok Saldıran Vuruş oynar → Poison 1
YankiPlusBicakYagmuru_SixHitsSixPoison         // spec §8.3 örneği
EnemyDiesMidMultiHit_StopsRemainingHits        // Review Focus 1: düşman Hp 3 → Won, Poison 2, hata yok
```

- [ ] **Step 2: Başarısız olduğunu gör** — Run: `dotnet test --filter FullyQualifiedName~StrikerTests` · Expected: FAIL
- [ ] **Step 3: Kartları ve pasifi yaz.**
- [ ] **Step 4: Tüm testleri geçir** — Run: `dotnet test` · Expected: PASS
- [ ] **Step 5: Commit** — `git add 8s && git commit -m "feat(8s): Çok Saldıran hero"`

---

### Task 8: Gölge — Gizli ve Pusu

**Files:**
- Create: `8s/src/EightS.Core/Cards/Catalog/ShadowCards.cs`
- Modify: `Cards/Catalog/Catalog.cs`, `Combat/Combat.cs` (oynama adımları 4 ve 7, tur sonu adımı 3, düşman saldırısında ıska)
- Test: `8s/tests/EightS.Core.Tests/Heroes/ShadowTests.cs`

**Interfaces:**
- Produces: `public static class ShadowCards { public static IReadOnlyList<CardDef> All { get; } }`
- Gizlenme (Gölgelere Karış etkisi): `Hidden = true`, `HiddenOnTurn = Turn`, `AmbushReady = true`.
- Pusu (oynama adımı 4): `Kind == Attack`, `Hidden` ve `AmbushReady` ise o oynama boyunca `AttackMultiplier = 2`, `AmbushReady = false`. Oynama bitince `AttackMultiplier = 1`.
- Gizliliğin bitişi (oynama adımı 7): `Kind == Attack`, `Hidden` ve `Turn > HiddenOnTurn` ise `Hidden = false`.
- Gizlilik süresi (tur sonu adımı 3): `Hidden` ve `Turn > HiddenOnTurn` ise `Hidden = false`.
- Düşman saldırısı: `Hidden` iken her vuruş ıskalar. Block hamleleri normal çalışır.

| id | Ad | Kind / Type | Mal. | Ana | Etki |
|---|---|---|---|---|---|
| golgelere_karis | Gölgelere Karış | Skill / Mental | 3 | — | Gizlenme |
| golge_hanceri | Gölge Hançeri | Attack / Mental | 1 | 6 | `HitEnemy(Main, Mental)`; `Hidden` ise `GainMana(1)` |
| zihin_bulandir | Zihin Bulandır | Attack / Mental | 1 | 4 | `HitEnemy(Main, Mental)`; `ApplyWeak(2)` |
| kafa_karisikligi | Kafa Karışıklığı | Skill / Mental | 2 | — | `ApplyStun()` |

Hepsi `owner: Hero.Shadow`, bedel `Provoke`.

- [ ] **Step 1: Failing testleri yaz**

Değer Theory'si: `golgelere_karis 3,-1,-1,-1,2,1` · `golge_hanceri 1,6,9,12,1,1` · `zihin_bulandir 1,4,6,8,1,1` · `kafa_karisikligi 2,-1,-1,-1,1,0` · hepsi `Price.Provoke`.
```csharp
Hidden_EnemyAttacksMiss                         // Attack(10) → oyuncu Hp 70
Hidden_EnemyBlockMoveStillWorks                 // Block(5) → Enemy.Block 5
Ambush_FirstAttackNextTurnDoubles_ThenHiddenEnds   // 2. tur Hançer → −12, Hidden false; ikinci Hançer → −6
GolgeHanceri_RefundsManaOnlyWhileHidden         // gizli: Mana 3−1+1 = 3; değilken 2
Hidden_EndsAtEndOfNextTurn_WithoutAttacking     // Review Focus 5: Attack(10): 1. düşman turu ıska, 2. düşman turu Hp 60
SameTurnAttackAfterHiding_UsesAmbush_StaysHidden   // Corrupted Gölgelere Karış (1 mana) + Hançer → −12, Hidden true, düşman ıskalar
ZihinBulandir_FourDamage_TwoWeak
KafaKarisikligi_EnemySkipsMove
```

- [ ] **Step 2: Başarısız olduğunu gör** — Run: `dotnet test --filter FullyQualifiedName~ShadowTests` · Expected: FAIL
- [ ] **Step 3: Kartları, Gizli ve Pusu kurallarını yaz.**
- [ ] **Step 4: Tüm testleri geçir** — Run: `dotnet test` · Expected: PASS
- [ ] **Step 5: Commit** — `git add 8s && git commit -m "feat(8s): Gölge hero"`

---

### Task 9: Mana — Birikim

**Files:**
- Create: `8s/src/EightS.Core/Cards/Catalog/ManaCards.cs`
- Modify: `Cards/Catalog/Catalog.cs`, `Combat/Combat.cs` (tur sonu adımı 1)
- Test: `8s/tests/EightS.Core.Tests/Heroes/ManaTests.cs`

**Interfaces:**
- Produces: `public static class ManaCards { public static IReadOnlyList<CardDef> All { get; } }`
- Birikim (tur sonu adımı 1): `Hero == Mana` ise `Reserve = min(ReserveCap, Reserve + Mana)`; sonra her kahramanda `Mana = 0`. Harcama sırası ve X hesabı Task 2'de zaten var.

| id | Ad | Kind / Type | Mal. | Ana | Etki |
|---|---|---|---|---|---|
| kivilcim | Kıvılcım | Attack / Void | 1 | 5 | `HitEnemy(Main, Void)` |
| genisle | Genişle | Skill / Void, Exhaust | 2 | 1 | `ExtraManaPerTurn += Main` |
| yarik | Yarık | Attack / Void, Exhaust | X | 4 | `LastX > 0` ise `HitEnemy(Main * LastX, Void)` |
| kara_delik | Kara Delik | Attack / Void, Exhaust | 6 | 30 | `HitEnemy(Main, Void)` |

Hepsi `owner: Hero.Mana`, bedel `Seal`.

- [ ] **Step 1: Failing testleri yaz**

Değer Theory'si: `kivilcim 1,5,8,10,1,1` · `genisle 2,1,2,3,2,2` · `yarik -1,4,6,8,-1,-1` · `kara_delik 6,30,45,60,6,6` · hepsi `Price.Seal`.
```csharp
Birikim_BanksUnusedMana                          // EndTurn → Reserve 3, Mana 3
Birikim_CapsAtTen                                // 4 boş tur → 10
Birikim_SpentAfterTurnMana                       // Reserve 3, Kıvılcım → Mana 2, Reserve 3
OtherHeroes_DoNotBank                            // Savunmacı → Reserve 0
KaraDelik_PlayableOnSecondTurn_ThirtyVoid        // deste: 5 Filler, sonra kara_delik. 1. tur boş geç; 2. tur 3+3 = 6
                                                 // → düşman Block 10 iken Hp −30; Mana 0, Reserve 0
KaraDelik_Corrupted_SixtyAndSeal                 // sonraki tur Mana 2
Genisle_AddsManaFromNextTurn_Stacks              // oynandığı tur Mana 1; sonraki tur 4; Holy → 5
Yarik_UsesTurnManaPlusReserve                    // Mana 3 + Reserve 4 → −28, ikisi 0, ExhaustPile'da
Yarik_WithZeroMana_NoHit_NoThrow                 // Review Focus 3: düşman Hp değişmez
Nefes_ExtraManaIsBanked                          // spec §8.3: Nefes → kullanılmayan 4 mana → Reserve 4
```

- [ ] **Step 2: Başarısız olduğunu gör** — Run: `dotnet test --filter FullyQualifiedName~ManaTests` · Expected: FAIL
- [ ] **Step 3: Kartları ve Birikim'i yaz.**
- [ ] **Step 4: Tüm testleri geçir** — Run: `dotnet test` · Expected: PASS
- [ ] **Step 5: Commit** — `git add 8s && git commit -m "feat(8s): Mana hero"`

---

### Task 10: Başlangıç desteleri, katalog bütünlüğü ve uçtan uca savaş

**Files:**
- Modify: `8s/src/EightS.Core/Cards/Catalog/Catalog.cs`
- Test: `8s/tests/EightS.Core.Tests/Cards/CatalogTests.cs`, `8s/tests/EightS.Core.Tests/SmokeTests.cs`

**Interfaces:**
- Produces: `public static IReadOnlyList<CardInstance> Catalog.StartingDeck(Hero hero);` → 3 `vurus`, 3 `siper`, ve o kahramanın 4 kartı (`DefenderCards.All` vb. sırasıyla); toplam 10.
- Test yardımcısı (SmokeTests içinde): `static void Autoplay(Combat c, int maxTurns = 50)` — her turda elde `CanPlay` olan ilk kartı, oynanabilir kart kalmayana kadar oynar, sonra `EndTurn`; savaş biterse durur.

- [ ] **Step 1: Failing testleri yaz**

```csharp
[Theory] [InlineData(Hero.Defender)] [InlineData(Hero.Striker)] [InlineData(Hero.Shadow)] [InlineData(Hero.Mana)]
public void StartingDeck_ThreeVurusThreeSiperFourHeroCards(Hero h) {
    var d = Catalog.StartingDeck(h);
    Assert.Equal(10, d.Count);
    Assert.Equal(3, d.Count(x => x.Id == "vurus")); Assert.Equal(3, d.Count(x => x.Id == "siper"));
    Assert.Equal(4, d.Count(x => x.Def.Owner == h));
}
[Fact] public void Catalog_HasThirtyCards_WithUniqueIds() {
    Assert.Equal(30, Catalog.All.Count);
    Assert.Equal(30, Catalog.All.Select(d => d.Id).Distinct().Count());
}
[Fact] public void Corrupted_IsNeverWorseThanHoly() {            // spec §3 kaçınılacaklar
    foreach (var d in Catalog.All) {
        var h = new CardInstance(d, Blessing.Holy); var c = new CardInstance(d, Blessing.Corrupted);
        Assert.True(c.Main > h.Main || c.Cost < h.Cost, d.Id);
    }
}
[Theory] [InlineData(Hero.Defender)] [InlineData(Hero.Striker)] [InlineData(Hero.Shadow)] [InlineData(Hero.Mana)]
public void Smoke_StartingDeckCombat_Finishes(Hero h) {
    for (int seed = 1; seed <= 5; seed++) {
        var enemy = new Enemy("Test", 60, new[] { Intent.Attack(8), Intent.Block(6), Intent.Attack(5, hits: 2) });
        var c = new Combat(h, Catalog.StartingDeck(h), enemy, seed: seed); c.Start();
        Autoplay(c);
        Assert.NotEqual(CombatOutcome.Ongoing, c.Outcome);
    }
}
```

- [ ] **Step 2: Başarısız olduğunu gör** — Run: `dotnet test --filter "FullyQualifiedName~CatalogTests|FullyQualifiedName~SmokeTests"` · Expected: FAIL
- [ ] **Step 3: `StartingDeck`'i yaz.** Katalogda eksik ya da yanlış kart varsa testler gösterir; düzelt.
- [ ] **Step 4: Tüm testleri geçir** — Run: `dotnet test` · Expected: PASS, 0 failed
- [ ] **Step 5: Commit** — `git add 8s && git commit -m "feat(8s): starting decks, catalog integrity, smoke combats"`
