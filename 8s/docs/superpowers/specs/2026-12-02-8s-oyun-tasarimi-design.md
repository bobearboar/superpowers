# 8's — Oyun Tasarımı

**Tarih:** 2026-12-02
**Durum:** Taslak, onay bekliyor
**Yerini aldığı belge:** `2026-12-02-kahramanlar-ve-holy-corrupted-design.md`. O belgedeki kararların hâlâ geçerli olanları buraya taşındı. Değişenler bu belgede yazıyor; çelişki olursa bu belge geçerlidir.

**İşaretler:**
- **[Karar]** Sizin verdiğiniz karar.
- **[Öneri]** Tasarım sırasında benim verdiğim ve itiraz edilmeyen karar. Değiştirebilirsiniz.

Sayılar (mana, hasar, can, altın) başlangıç değerleridir. Asıl değerler oyun test edilirken ayarlanacak.

---

## 1. Amaç ve neden

8's, Android için tek oyunculu, eskiz tarzında çizilmiş, tempolu bir kart savaşı macerasıdır. Oyuncu 4 kahramandan birini seçer, dallanan bir haritada ilerler, kart kombinasyonlarıyla savaşır ve iki bölümün sonunda iki tanrıyı yener. Asıl hedef 8 tanrının hepsini yenmektir **[Karar]**. Bunun için 4 kahramanın hepsiyle oynamak gerekir. Aynı kahramanla tekrar oynamak da farklı build'ler sayesinde anlamlıdır **[Karar]**.

**Kim yapıyor:** Ekip yok. Oyunu siz ve Claude birlikte yapıyorsunuz **[Karar]**. Bu yüzden her teknik ve görsel seçim, Claude'un tek başına üretip test edebileceği şekilde yapıldı: oyun web teknolojisiyle yazılıyor ve bütün görseller kodla çiziliyor. Her sürüm telefonda bir bağlantıyla oynanabiliyor.

## 2. Hedefler, hedef olmayanlar, kaçınılacaklar

**Hedefler**
- **Tempo** **[Karar]:** Normal bir savaş 3–5 tur, bir oyun yaklaşık 25–30 dakika sürer **[Öneri]**.
- 4 kahraman var ve her biri ilk turlarda bile kendine özgü hissettiriyor. Her kahramanın içinde en az iki build yolu var.
- Holy/Corrupted her oyunda gerçek bir "risk alayım mı?" kararı yaratıyor.
- Telefonda okunaklı, canlı ama dikkat dağıtmayan bir görünüm **[Karar]**.
- Her sürüm, kurulum gerektirmeden telefonda bir bağlantıyla oynanabiliyor.

**Hedef olmayanlar (ilk sürüm için)**
- PvP, çevrimiçi özellikler, hesaplar.
- Uygulama içi satın alma ve reklam.
- Türkçe dışındaki diller **[Öneri]**.
- Profesyonel illüstratör düzeyinde çizim. Eskiz tarzı bilerek seçildi.

**Kaçınılacaklar (çalışsa bile başarısızlık sayılır)**
- Zayıf ya da sıkıcı bir kahraman. Oyuncu hedef için 4'ünü de oynamak zorunda.
- Yavaş oyun: uzun savaşlar, turlarca beklemek, gereksiz onay ekranları.
- Corrupted'ın her zaman doğru seçim olması, ya da hiçbir zaman seçilmemesi.
- Tanrısal kartların oyunu bozması (bu yüzden savaşta tek kullanımlıklar).
- Telefonda okunamayan kartlar, dikkat dağıtan animasyonlar.

## 3. Kısıtlar

- **Geliştirme:** Kullanıcı ve Claude. Claude bulut ortamında çalışıyor, masaüstü programlarını (Unity gibi) açamıyor.
- **Platform:** Android telefon, **dikey ekran** **[Öneri]**. Orta seviye bir telefonda akıcı çalışmalı.
- **Görseller:** Dışarıdan çizim yok. Kartlar, düşmanlar, arka planlar ve arayüzün tamamı kodla (SVG) eskiz tarzında çizilir.
- **Metin:** Türkçe.
- **Kart metni:** Kısa. Bir kartta en fazla 1–2 anahtar kelime.

## 4. Değerlendirilen yollar

### 4.1 Platform

| Yol | Artı | Eksi |
|---|---|---|
| **Web teknolojisi + Android'e paketleme** ✅ | Claude yazar, çalıştırır ve kendisi test eder. Her sürüm telefonda bir bağlantıyla oynanır. Görseller ile oyun aynı teknolojide. | Bir oyun motorunun hazır araçları yok. |
| Unity | Mobilde en oturmuş motor, büyük hazır içerik mağazası. | Claude editörü açamaz, oyunu göremez, Android dosyasını üretemez. Her denemede kullanıcının bilgisayarda Unity açması gerekir. |
| Godot | Ücretsiz, hafif. | Oyunu telefona bu kadar kolay ulaştırmak mümkün değil. C# ile Android çıkışı hâlâ deneysel. |

İlk tercih Unity'ydi **[Karar]**. Ekip olmadığı öğrenilince web önerildi ve itiraz edilmedi **[Öneri]**.

### 4.2 Görsel tarz

Gravür, resimli karanlık fantastik, piksel ve düz/sembolik tarzlar örnek kartlarla gösterildi. Önce gravür seçildi, sonra aynı kartlar eskiz tarzında çizildi ve **eskiz seçildi** **[Karar]**. Eskiz, Claude'un yüzlerce kartı ve büyük sahneleri tutarlı kalitede çizebileceği tarz.

### 4.3 Holy/Corrupted nereden gelir

İki sabit tür (her kahramanda aynı kural) ✅ **[Karar]**. Tanrıya göre değişen etkiler, tasarım ve denge yükü yüzünden elendi.

### 4.4 Güç türleri kahramanlara nasıl dağıtılır

Her kahramana tek tür ✅. Seçim "en stabil olan" ölçütüyle Claude'a bırakılmıştı **[Karar]**. Tek istisna Gölge: Gölge'nin bir de yan türü (Zehir) var **[Karar]**.

### 4.5 Elektrik

| Yol | Sonuç |
|---|---|
| 5. güç türü | Reddedildi **[Karar]** |
| Zihinsel'in yerine geçmesi | Seçilmedi |
| **Tanrısal kart kategorisi** ✅ | Elektrik, Doğa/Bitki ve Işık, tanrısal kartların 3 kategorisi oldu **[Karar]** |

### 4.6 Bulmacalar

Yazılı bilmeceler, görsel desen bulmacaları ve kart bulmacaları değerlendirildi. **Yazılı bilmeceler ile görsel bulmacaların karışımı** seçildi **[Karar]**.

### 4.7 Tempo

Tempo hem zorlanıyor (düşman öfkesi) hem ödüllendiriliyor (hız ödülü) **[Öneri]**.

## 5. Bir oyunun akışı

```
Kahraman seç
   ▼
BÖLÜM 1 haritası (yaklaşık 10 durak, rotayı oyuncu seçer)
   ▼
BOSS 1 (tanrı) → kahramanın 3 tanrısal kartından birini seç
   ▼
BÖLÜM 2 haritası (yaklaşık 10 durak)
   ▼
SON BOSS (tanrı) → o kahramanla oyun biter
```

- Her kahramanın kendi 2 bossu var; 4 × 2 = 8 boss, ve bunlar 8 tanrıdır **[Karar]**.
- Ana menüde yenilen tanrılar görünür. 8'i de yenilince oyun tamamlanmış sayılır.
- 4 kahramanın hepsi baştan açıktır **[Öneri]**.
- Can savaştan savaşa taşınır.
- Oyun her duraktan sonra otomatik kaydedilir. Uygulama kapanınca kaldığı yerden devam eder. Savaşın ortasında kapanırsa o savaş baştan başlar **[Öneri]**.
- Oyuncu ölürse oyun biter ve kahraman seçimine dönülür.

## 6. Harita

**Yapı [Öneri]:** Her bölümde 9 sıra durak bulunur, 10. sıra bosstur. Her sırada 2–4 durak olur ve duraklar bir sonraki sıraya dallanan yollarla bağlanır. Oyuncu her sırada bir durak seçer. Harita, oyunun başında rastgele (seed ile) üretilir.

| Durak | Ne olur | Bölüm başına [Öneri] |
|---|---|---|
| Savaş | Normal düşman | Duraklarin yaklaşık yarısı |
| Mini boss | Güçlendirilmiş düşman, isteğe bağlı yollarda | 1–2 |
| Market | Alışveriş | 1–2 |
| Bulmaca | Görsel bulmaca ya da yazılı bilmece | 2 |
| Tapınak | Bir kartı Holy yap | 1 |
| Karanlık Sunak | Bir kartı Corrupted yap | 1 |
| Tanrı bilmecesi | Yalnızca Bölüm 2'de, oyun başına en fazla 1, %50 ihtimalle çıkar | 0–1 |
| Boss | Bölüm sonu | 1 |

Kurallar **[Öneri]:** İlk sıra her zaman savaştır. Boss'tan önceki sıra her zaman bir market ya da Tapınak içerir. Aynı türden iki özel durak (market, bulmaca, tapınak, sunak) arka arkaya gelmez.

## 7. Ekonomi

| Kaynak | Altın [Öneri] |
|---|---|
| Başlangıç | 50 |
| Normal savaş | 15–20 |
| Hız ödülü: savaşı oyuncunun 3. turu bitmeden kazanmak | +10 |
| Mini boss | 40 |
| Boss | 80 |

**Kart nadirliği [Öneri]:** Kartlar *yaygın* ya da *nadir*dir. Her kahramanın kartlarının yaklaşık üçte biri nadirdir. Ödül seçeneklerinde her kartın nadir çıkma ihtimali %20'dir. Başlangıç kartları, beyaz kartlar ve tanrısal kartlar bu sistemin dışındadır (beyaz kartlar hep yaygın sayılır).

**Market [Karar: market var; içerik ve fiyatlar Öneri]:**
- 3 kahraman kartı ve 2 beyaz kart satılır. Yaygın kart 50, nadir kart 80 altın.
- Desteden bir kart çıkarma: 75 altın, her ziyarette bir kez.
- Can yenileme: 40 altına 20 can.

**Savaş ödülü [Öneri]:** Normal savaş ve mini boss sonrasında 3 karttan biri desteye eklenebilir; atlamak da mümkün. Ödül kartları çoğunlukla kahramanın kendi kartlarından, bazen de beyaz kartlardan gelir.

## 8. Savaş kuralları

### 8.1 Temel tur [Öneri, v1'den]

- Her tur başında **3 mana** gelir ve **5 kart** çekilir. Elde en fazla 10 kart olabilir.
- Kullanılmayan mana tur sonunda yanar (Mana kahramanı hariç, bkz. §9.4).
- Tur sonunda eldeki kartlar atılır. Çekme destesi biterse atılanlar karıştırılıp yeni çekme destesi olur.
- **Kalkan** gelen hasarı karşılar ve oyuncunun turu başında sıfırlanır (Savunmacı hariç).
- Düşmanlar bir sonraki hamlelerini önceden gösterir.
- Oyuncunun canı 70. Savaşlarda tek düşman olur.

### 8.2 Tempo kuralları

- **Düşman öfkesi [Öneri]:** Düşmanın 5. turundan itibaren saldırıları her tur birikerek +2 artar (5. turda +2, 6. turda +4...). Bosslar ve mini bosslar dahil.
- **Hız ödülü:** bkz. §7.
- **Zincir [Öneri]:** Oyuncunun o tur oynadığı kart sayısı. Bazı kartlar "bu tur 3. ya da sonraki kartınsa" gibi Zincir koşulları taşır. Ekranda sayaç olarak görünür.
- **Otomatik tur bitişi [Öneri]:** Oynanabilir kart kalmayınca tur kendiliğinden biter. Ayarlardan kapatılabilir.

### 8.3 Güç türleri

4 güç türü var: **Fiziksel, Zehir, Void, Zihinsel** **[Karar]**.

| Tür | Ne yapar | Kalkana takılır mı? |
|---|---|---|
| Fiziksel | Anında, düz hasar. | Evet |
| Zehir | Düşmanda *Zehir X* birikir. Düşmanın her tur başında X hasar verir, sonra X bir azalır. Zehir kartlarının doğrudan vuruşu kalkana takılır, biriken zehir takılmaz. | Biriken zehir: hayır |
| Void | Anında, büyük hasar. Pahalı. Void kartlarının çoğu **Boşluğa Düşer**: oynandıktan sonra o savaş boyunca desteye dönmez. | Hayır |
| Zihinsel | Önce kontrol: **Zayıflık X** (düşman X tur boyunca %25 az hasar verir) ve **Sersemlik** (düşmanın bir sonraki hamlesi iptal; art arda iki tur olmaz). | Evet |
| Tanrısal | Yalnızca tanrısal kartlarda. | Hayır |

Zayıflık ile Kışkırtma birlikteyse: `(hasar + Kışkırtma) × 3 / 4`, aşağı yuvarlanır.

### 8.4 Holy ve Corrupted [v1'den, Karar + Öneri]

- Bir kart **ya** Holy **ya** Corrupted olur, ikisi birden olmaz. Seçim o oyun boyunca kalıcıdır.
- Holy, haritadaki **Tapınak**'ta; Corrupted, **Karanlık Sunak**'ta yapılır. İkisi de ücretsizdir; oyuncu destesinden bir kart seçer ya da durağı geçer **[Öneri]**.
- Her kartın tek bir **ana sayısı** vardır. Holy bu sayıyı **×1,5** yapar (yukarı yuvarla), Corrupted **×2** yapar. Ana sayı 1 ise Holy 2, Corrupted 3 yapar.
- Ana sayısı olmayan kartta Holy maliyeti 1, Corrupted 2 düşürür (en az 0). X kartların maliyeti değişmez.
- Corrupted kart, her oynanışında, etkisinden sonra bir **bedel** öder:

| Bedel | Etki |
|---|---|
| Lanet | Çekme destesine o savaşa özel, oynanamaz bir Lanet kartı karıştırılır. |
| Mühür | Bir sonraki tura 1 eksik manayla başlarsın (en az 0). |
| Kan | 3 can kaybedersin (kalkanı yok sayar). |
| Kışkırtma | Düşmanın saldırıları o savaş boyunca +1 hasar kazanır. Birikir. |

- Kahraman kartlarında bedel kahramana göre sabittir: Savunmacı Kışkırtma, Çok Saldıran Kan, Gölge Kışkırtma, Mana Mühür. Beyaz kartların bedeli tabloda yazar.
- İlke: Corrupted hali hiçbir kartta Holy halinden kötü olmamalı.
- Tanrısal kartlar ve üretilmiş kartlar (Kıvılcık) Holy ya da Corrupted olamaz.

## 9. Kahramanlar

İsimler geçicidir. Her kahramanın bir **kalem rengi** var; kart çerçevesi ve çizimlerdeki renk taraması bu renktedir **[Öneri]**.

### 9.1 Savunmacı — Fiziksel — kırmızı

**Kimlik:** Daha az hasar alır, kartlarını savunmada kullanır, canı azaldıkça daha sert vurur **[Karar]**.

- **Pasif 1, Sağlam Duruş:** Kalkanın tur başında tamamen gitmez, yarısı (aşağı yuvarla) kalır.
- **Pasif 2, Yaralı Öfke [Karar, sayılar Öneri]:** Her eksik 10 can için saldırı kartlarının her vuruşu +1 hasar verir.

| Kart | Tür | Mana | Ana | Etki |
|---|---|---|---|---|
| Siperlen | Beceri | 1 | 6 | 6 Kalkan |
| Kalkan Darbesi | Saldırı | 1 | 100 | Kalkanının %100'ü kadar Fiziksel hasar, sonra Kalkan 0 olur **[Karar: kalkanı harcar]**. Holy %150, Corrupted %200. |
| Karşılık | Beceri | 2 | 5 | Düşmanın bu turki saldırılarından tamamen blokladığın her biri için saldırana 5 Fiziksel hasar |
| Demir Duvar | Beceri | 2 | 12 | 12 Kalkan |

**Build yolları:** Duvar (kalkan biriktir, Kalkan Darbesi ile boşalt), Diken (Karşılık), Yaralı Dev (canı bilerek düşük tut, Yaralı Öfke ile vur).
**Bosslar neyi sınar:** Kalkanı delen ya da her tur güçlenen düşman.

### 9.2 Çok Saldıran — Zehir — yeşil

**Kimlik:** Çok sayıda küçük, ucuz saldırı. Her vuruş zehir bırakır.

- **Pasif, Zehirli Uç:** Her vuruş düşmana 1 Zehir ekler (bloklansa bile).

| Kart | Tür | Mana | Ana | Etki |
|---|---|---|---|---|
| Hızlı Kesik | Saldırı | 0 | 2 | 2 hasar |
| Bıçak Yağmuru | Saldırı | 1 | 2 | 3 kez 2 hasar |
| Zehir Sür | Beceri | 1 | 4 | 4 Zehir |
| Son Damla | Saldırı | 2 | — | Düşmandaki Zehir kadar anında hasar, sonra Zehir 0 olur |

**Build yolları:** Fırtına (çok ucuz kart, Zincir), Salgın (zehri büyüt, Son Damla ile bitir).
**Bosslar neyi sınar:** Vuruş başına hasar yansıtan ya da zehri temizleyen düşman.

### 9.3 Gölge — Zihinsel, yan tür Zehir — mavi

**Kimlik:** Gizlenir, pusudan vurur, can yeniler **[Karar]**. Zehir kullanır **[Karar]**. Elektriği tanrısal kartından alır.

- **Gizli:** Düşman saldırıları ıskalar; saldırı olmayan hamleleri çalışır. Gizlilik, bir sonraki turunda ilk saldırını yaptığında ya da en geç o turun sonunda biter **[Öneri]**.
- **Pasif, Pusu:** Gizliyken yaptığın ilk saldırı 2 kat hasar verir ve verdiği hasarın yarısı (aşağı yuvarla) kadar can kazanırsın **[Karar: iyileşme; oran Öneri]**.

| Kart | Tür | Mana | Ana | Etki |
|---|---|---|---|---|
| Gölgelere Karış | Beceri | 2 | — | Gizli olursun **[Öneri: 3'ten 2'ye indi]** |
| Gölge Hançeri | Saldırı / Zihinsel | 1 | 6 | 6 hasar. Gizliysen 1 mana geri kazan. |
| Zehirli Bıçak | Saldırı / Zehir | 1 | 4 | 2 hasar ve 4 Zehir. Pusu bu karttaki zehri de ikiye katlar. |
| Zihin Bulandır | Saldırı / Zihinsel | 1 | 4 | 4 hasar, 2 Zayıflık |
| Kafa Karışıklığı | Beceri / Zihinsel | 2 | — | Sersemlik |

**Build yolları:** Pusucu (gizlen-vur-iyileş döngüsü), Akıl Oyunu (Zayıflık ve Sersemlik), Zehirli Gölge (pusudan büyük zehir).
**Bosslar neyi sınar:** Gizliliği bozan ya da oyuncu gizlenirken güç toplayan düşman.

### 9.4 Mana — Void — mor

**Kimlik:** Manasını büyütür ve hızlı harcar. Hem mana veren hem vuran kartlar, ucuz tek kullanımlık Kıvılcıklar ve onları üreten kartlar **[Karar]**. Uzun beklemek yok: en büyük kart bile en fazla 1 tur bekletir.

- **Pasif, Birikim:** Tur sonunda kullanılmayan mana yanmaz, Birikim'e geçer (en fazla 10). Önce turun manası, sonra Birikim harcanır. Savaş bitince sıfırlanır.
- **Kıvılcık (üretilmiş kart):** 0 mana, 4 Void hasar, Boşluğa Düşer. Desteye kalıcı girmez, ödül olarak çıkmaz. El doluysa (10 kart) eklenmez.

| Kart | Tür | Mana | Ana | Etki |
|---|---|---|---|---|
| Kıvılcım | Saldırı | 1 | 5 | 5 Void hasar |
| Kıvılcım Ocağı | Beceri | 1 | 2 | Eline 2 Kıvılcık ekle |
| Emici Dokunuş | Saldırı | 1 | 5 | 5 Void hasar, sonraki tur +1 mana |
| Genişle | Beceri | 2 | 1 | Bu savaş boyunca her tur +1 mana. Boşluğa Düşer. |
| Yarık | Saldırı | X | 4 | Harcanan her mana için 4 Void hasar. Boşluğa Düşer. |
| Kara Delik | Saldırı | 6 | 30 | 30 Void hasar. Boşluğa Düşer. |

**Build yolları:** Kıvılcık Fırtınası (Ocak + Zincir), Akış (Genişle, her tur çok yetenek), Patlama (1 tur biriktir, Kara Delik ya da Yarık).
**Bosslar neyi sınar:** Birikim'i çalan ya da her tur sertleşen düşman.

### 9.5 Başlangıç desteleri [Öneri]

10 kart: 3 beyaz Vuruş, 3 beyaz Siper ve 4 kahraman kartı.
- Savunmacı: Siperlen, Kalkan Darbesi, Karşılık, Demir Duvar
- Çok Saldıran: Hızlı Kesik, Bıçak Yağmuru, Zehir Sür, Son Damla
- Gölge: Gölgelere Karış, Gölge Hançeri, Zehirli Bıçak, Zihin Bulandır
- Mana: Kıvılcım, Kıvılcım Ocağı, Emici Dokunuş, Yarık

## 10. Ortak kart havuzu (beyaz)

Çoğu işlevsellik kartı **[Karar]**. Beyaz bir kart, aynı manadaki kahraman kartından zayıf olmalı. Kalın sayı ana sayıdır.

| Kart | Tür | Mana | Normal | Holy | Corrupted |
|---|---|---|---|---|---|
| Hazırlık | Beceri | 1 | **2** kart çek | 3 | 4 + Lanet |
| Nefes | Beceri, Boşluğa Düşer | 0 | Bu tur **+1** mana | +2 | +3 + Kan |
| Sakla | Beceri | 1 | Tur sonunda elinden **1** kartı sonraki tura sakla | 2 | 3 + Kan |
| Ayıkla | Beceri | 1 | Elinden **1** kartı savaş boyunca çıkar (Lanet dahil), 1 kart çek | 2 | 3 + Kışkırtma |
| Ara | Beceri | 1 | Çekme destesinin üstündeki **3** karta bak, 1'ini al | 5 | 6 + Lanet |
| Geri Çağır | Beceri | 1 | Atılanlardan **1** kartı eline al | 2 | 3 + Mühür |
| Yankı | Beceri | 2 | Bu tur sonraki **1** kart (0–1 manalık) iki kez etki eder; bedel bir kez ödenir | 2 | 3 + Lanet |
| Hazır Ol | Beceri | 1 | **4** Kalkan, 1 kart çek | 6 | 8 + Mühür |
| İlk Yardım | Beceri, Boşluğa Düşer | 1 | **4** can | 6 | 8 + Kışkırtma |
| Vuruş | Saldırı / Fiziksel | 1 | **6** hasar | 9 | 12 + Kan |
| Siper | Beceri | 1 | **5** Kalkan | 8 | 10 + Lanet |
| Zehirli Diken | Beceri / Zehir | 1 | **3** Zehir | 5 | 6 + Kan |
| Sarsma | Saldırı / Zihinsel | 1 | 3 hasar, **1** Zayıflık | 2 Zayıflık | 3 Zayıflık + Kışkırtma |
| Boşluk Kıvılcımı | Saldırı / Void, Boşluğa Düşer | 2 | **7** hasar | 11 | 14 + Mühür |
| Atılım | Saldırı / Fiziksel | 0 | **3** hasar. Bu tur ilk kartınsa 1 kart çek. | 5 | 6 + Kan |
| Seri Darbe | Saldırı / Fiziksel | 1 | **4** hasar. Bu tur 3. ya da sonraki kartınsa iki kez vurur. | 6 | 8 + Kışkırtma |
| Hızlan | Beceri | 1 | **2** kart çek. Bu tur 2. ya da sonraki kartınsa 1 mana geri kazan. | 3 | 4 + Lanet |

Son üç kart Zincir kartlarıdır **[Öneri]**.

## 11. Tanrısal kartlar

**Yapı [Karar]:** 3 kategori (Elektrik, Doğa/Bitki, Işık). Her kategoride 2 ortak kart var ve her ortak kartın 2 kahramana özel hali var: toplam 12 kart. Her kahraman her kategoriden tam bir kart alır, yani her kahramanın 3 tanrısal kartı vardır. Diğer kartlardan gerçekten çok daha güçlüdürler **[Karar]**.

| Kategori | Ortak kart | Kahraman | Kart (mana) | Etki |
|---|---|---|---|---|
| Elektrik | Zincirleme Şimşek | Gölge | Zehirli Şimşek (2) | Düşmanı sersemletir (art arda kuralına uyar), düşmandaki Zehri ikiye katlar. Gizliysen 0 mana. |
| | | Çok Saldıran | Şimşek Yağmuru (2) | 8 kez 1 tanrısal hasar; Zincir sayacı +3 |
| | Fırtına Çekirdeği | Savunmacı | Şarjlı Kalkan (2) | 12 Kalkan. Düşmanın sıradaki turunda seni vuran (bloklansa bile) her saldırı, saldırana 6 tanrısal hasar verir. |
| | | Mana | Fırtına Çekirdeği (1) | Bu savaş boyunca her tur +2 mana |
| Doğa/Bitki | Dikenli Sarmaşık | Savunmacı | Diken Zırhı (1) | Bu savaş boyunca seni vuran her saldırı, saldırana 3 tanrısal hasar verir |
| | | Çok Saldıran | Zehir Sarmaşığı (2) | Bu savaş boyunca her tur başında düşmana 3 Zehir |
| | Hayat Ağacı | Gölge | Hayat Ağacı (2) | 15 can. Bu savaş boyunca Pusu iyileşmesi iki kat. |
| | | Mana | Kıvılcık Fidanı (1) | Bu savaş boyunca her tur başında eline 1 Kıvılcık |
| Işık | Kutsal Işın | Savunmacı | Şehit Işığı (2) | Bu tur canın 1'in altına düşmez. Sonraki saldırın, eksik canının yarısı kadar fazladan tanrısal hasar verir. |
| | | Gölge | Kör Edici Işık (2) | Düşmanın sıradaki 2 turu boyunca Gizli olursun; bu sürede saldırmak gizliliği bozmaz ve her saldırın Pusu sayılır |
| | Güneş Patlaması | Çok Saldıran | Işık Hızı (1) | Bu tur oynadığın her kart 0 mana |
| | | Mana | Güneş Patlaması (X) | Harcanan her mana için 8 tanrısal hasar |

**Kurallar [Öneri]:**
- Hepsi **Boşluğa Düşer**: bir savaşta en fazla bir kez kullanılır.
- Verdikleri hasar **tanrısal**dır ve kalkanı deler.
- Holy ya da Corrupted olamazlar. Her tanrısal karttan destede en fazla bir tane bulunur.
- Yalnızca o kahramanın kendi 3 tanrısal kartı kazanılabilir.

**Nasıl kazanılır [Öneri]:** Boss 1'i yenince kahramanın 3 tanrısal kartından biri seçilir. Bölüm 2'deki tanrı bilmecesi doğru bilinirse kalan iki karttan biri rastgele verilir. Bir oyunda en fazla 2 tanrısal kart elde edilir.

## 12. Düşmanlar ve bosslar

- **Normal düşmanlar [Öneri]:** Bölüm başına 6 tür. Her birinin sırayla dönen bir hamle listesi vardır (saldırı, kalkan, kendini güçlendirme, oyuncuya Zayıflık gibi). Canları, savaşın 3–5 turda bitmesine göre ayarlanır.
- **Mini boss [Karar: mini boss var; nasıl yapıldığı Öneri]:** Normal bir düşmanın güçlendirilmiş hali: yaklaşık %60 daha fazla can ve bir özel yetenek. Bölüm başına 2 tür.
- **Bosslar:** 8 tanrı, her kahramanın 2'si **[Karar]**. Her boss, kendi kahramanının mekaniğini sınar (bkz. §9'daki "Bosslar neyi sınar"). Bossların iki aşaması olur: canı yarıya inince hamle listesi sertleşir **[Öneri]**.
- Tanrıların isimleri, görünüşleri ve hikâyeleri henüz belirlenmedi (bkz. §17).

## 13. Bulmacalar

**Karışık: yazılı bilmeceler ve görsel bulmacalar [Karar].**

- **Cevaplama [Öneri]:** Her bulmaca 4 şıklıdır (telefonda yazı yazmak yok). Tek cevap hakkı vardır. Süre sınırı yoktur.
- **Ödül [Karar: yeni kart; seçim biçimi Öneri]:** Doğru cevap → 3 karttan biri seçilir. Yanlış cevap → hiçbir şey kaybedilmez.
- **Görsel bulmacalar [Öneri]:** Oyunun kendi simgeleriyle (güç türü simgeleri, rünler, kart çizimleri) her seferinde yeniden üretilir. Üç tür:
  - *Desen sırası:* "Sıradaki simge hangisi?"
  - *Farklı olanı bul:* "Hangisi diğerlerine uymuyor?"
  - *Simge hesabı:* "Kılıç + Kılıç = 6, Kılıç + Damla = 5 ise Damla kaç?"
  Bölüm 2'de daha zorlaşırlar.
- **Yazılı bilmeceler [Öneri]:** Türkçe, en az 40 bilmecelik elle yazılmış bir havuz. Aynı oyunda bir bilmece tekrar çıkmaz.
- **Tanrı bilmecesi [Öneri]:** Daha zor, en az 8 bilmecelik ayrı bir havuz. Ödülü tanrısal karttır (bkz. §11).

## 14. Görünüm ve animasyon

### 14.1 Tarz [Karar: eskiz]

Titrek, elle çizilmiş gibi kalem çizgileri; keçeli kalem taramasıyla verilen renkler; el yazısı yazı tipi. Örnekler: https://claude.ai/artifact/WM28LUnqT47R1mQtV1vxQZ

| Kart | Görünüm |
|---|---|
| Beyaz (ortak) | Parlak beyaz kağıt **[Karar]** |
| Kahraman | Beyaz kağıt, kahramanın kalem renginde çerçeve ve tarama |
| Holy | Altına yakın, parlayan sarı **[Karar]**; etrafında pırıltılar ve hale |
| Corrupted | Siyah **[Karar]**; gerçekten lanetli: kenarlarda dikenler, akan kızıl mürekkep, parlayan çatlaklar, yırtık isim şeridi, ortadaki süs yerine kurukafa |
| Tanrısal | Kategorisine göre canlı bir çerçeve: Elektrik'te çıtırdayan şimşekler, Doğa'da büyüyen sarmaşıklar, Işık'ta dönen ışınlar **[Öneri]** |

- **Güç türü simgeleri:** kılıç (Fiziksel), damla (Zehir), girdap (Void), göz (Zihinsel). Kartın sağ alt köşesinde durur.
- **Kartlar kendi etkilerini anlatır [Karar]:** Çizim kartın ne yaptığını göstermelidir. Örneğin Siperlen'de oklar kalkandan seker, Gölgelere Karış'ta figür sise karışır ve ok ıskalar.

### 14.2 Arka plan [Karar: az hareketli, canlı]

Her bölümün eskiz tarzında kendi sahnesi vardır. Çizgiler el çizimi animasyon gibi saniyede birkaç kez hafifçe titreşir; bulutlar sürüklenir, yapraklar uçuşur, meşaleler titrer. Hareket hiçbir zaman kartlardan dikkati çalmaz. "Hareketi azalt" ayarı titreşimi ve parçacıkları kapatır.

### 14.3 Animasyonlar [Karar: kart animasyonları; ayrıntılar Öneri]

- Kartlar desteden ele uçarak gelir, sürüklenince havaya kalkar, oynanınca etkisine dönüşerek kaybolur.
- Holy kartlarda hafif pırıltı, Corrupted kartlarda ara ara akan mürekkep ve titreyen çatlaklar olur.
- Düşmanlar beklerken nefes alıp verir; vurulunca sarsılır ve üstlerinde eskiz bir çarpma yıldızı belirir. Hasar sayıları zıplayarak çıkar.
- Bütün animasyonlar kısa tutulur (tempo). Bir kart oynamak 0,4 saniyeden uzun sürmez **[Öneri]**.

### 14.4 Savaş ekranı (dikey) [Öneri]

```
┌────────────────────────────┐
│ ≡  Bölüm 1 · durak 3/10  45 altın │
│                            │
│        [düşman çizimi]     │
│        niyet: saldırı 8    │
│        can 42/60  kalkan 0 │
│                            │
│ Gölge  can 58/70  kalkan 6 │
│ mana ●●○   Zincir 2        │
│ ┌──┐┌──┐┌──┐┌──┐┌──┐       │
│ │  ││  ││  ││  ││  │  ← el │
│ └──┘└──┘└──┘└──┘└──┘       │
│ deste 12  atılan 3  [Turu bitir] │
└────────────────────────────┘
```

Kart, eldeyken üstüne dokunulunca büyür, yukarı sürüklenince oynanır.

## 15. Teknik yapı [Öneri]

- **Dil ve araçlar:** TypeScript, Vite. Ağır bir arayüz çatısı kullanılmaz.
- **Katmanlar:**
  - *Kural motoru:* Saf TypeScript, ekrandan bağımsız. Savaş, harita, ekonomi ve bulmaca üretimi burada. Vitest ile test edilir. Rastgelelik tamamen seed'lidir; aynı seed aynı oyunu üretir.
  - *Görseller:* SVG ve eskiz çizgiler için rough.js. Kart ve düşman çizimleri kodla tanımlanır.
  - *Arayüz:* DOM + SVG, animasyonlar CSS ve Web Animations API ile.
- **Test:** Kurallar birim testleriyle; ekranlar tarayıcıda otomatik ekran görüntüleriyle kontrol edilir.
- **Oynatma:** Her sürüm, telefonda açılan bir bağlantı olarak yayınlanır.
- **Android:** Oyun hazır olunca Capacitor ile Android uygulamasına paketlenir. Derleme ortamı (Android SDK) burada kurulamazsa GitHub Actions ile derlenir.
- **Kayıt:** Tarayıcının yerel depolaması. Kayıt formatı sürümlüdür, eski kayıtlar bozulmaz.
- **Kodun yeri:** Şimdilik bu depoda `8s/` klasöründe. Oyunun kendi deposuna taşınması önerilir.

## 16. Kullanıcının rolü

- Her sürümü telefonda oynayıp neyin keyifsiz, yavaş ya da dengesiz olduğunu söylemek. Oyun hissini yalnızca oynayan ölçebilir.
- Tasarım kararlarını vermek.
- Yayın zamanı geldiğinde Google Play geliştirici hesabı açmak (tek seferlik ücretli). Claude bunu sizin yerinize yapamaz.

## 17. Geliştiriciye kalanlar ve açık konular

**Geliştiriciye kalanlar:**
- Kesin sayılar ve denge.
- Kart listelerinin tamamı. İlk sürüm hedefi **[Öneri]**: kahraman başına 20 kart, 17 beyaz kart, 12 tanrısal kart.
- Normal düşmanların ve mini bossların tasarımı.
- Harita üretiminin ayrıntıları.
- Bilmece havuzunun metinleri ve görsel bulmaca üreticileri.
- Arayüz ayrıntıları (menüler, ayarlar, ödül ekranları).

**Henüz konuşulmayan açık konular:**
- 8 tanrının isimleri, görünüşleri ve dünyanın hikâyesi.
- Ses ve müzik.
- Oyunun kendi deposuna taşınması.
