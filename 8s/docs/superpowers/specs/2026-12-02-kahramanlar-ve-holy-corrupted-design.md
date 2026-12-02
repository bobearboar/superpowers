> **Bu belgenin yerini aldı:** `2026-12-02-8s-oyun-tasarimi-design.md`. Geçerli olan kararlar oraya taşındı; bu belge yalnızca geçmiş kaydı olarak duruyor.

# 8's — Kahramanlar, Güç Türleri ve Holy/Corrupted Tasarımı

**Tarih:** 2026-12-02
**Durum:** Taslak, onay bekliyor

**İşaretler:**
- **[Karar]** Sizin verdiğiniz karar.
- **[Öneri]** Tasarım sırasında benim verdiğim karar. Değiştirebilirsiniz.

Sayılar (mana, hasar, can) başlangıç değerleridir. Asıl değerler oyun test edilirken ayarlanacak.

---

## 1. Amaç ve neden

8's için 4 oynanabilir kahraman tasarlıyoruz. Her kahramanın kendine özgü bir oyun mantığı (mekaniği) olacak. Bunun üstüne, her kahramanda aynı şekilde çalışan bir kart güçlendirme sistemi ekliyoruz: **Holy** (güvenli, biraz daha iyi) ve **Corrupted** (çok daha güçlü ama bedelli).

Neden önemli: Oyunun asıl hedefi 8 bossun hepsini yenmek **[Karar]**. Bunun için oyuncu 4 kahramanın hepsiyle oynamak zorunda. Her kahraman ayrı bir oyun gibi hissettirmeli. Aynı kahramanla tekrar oynamak da farklı build'ler sayesinde anlamlı olmalı **[Karar]**.

## 2. Oyunun çerçevesi

Bu belge, aşağıdaki çerçevenin üzerine oturan kahraman ve güçlendirme sistemini tanımlar.

- **Platform:** Android **[Karar]**.
- **Tür:** Tek oyunculu macera. Düşmanlara kart kombinasyonlarıyla saldırılır **[Karar]**.
- **Bir oyunun akışı [Karar]:**

```
Başlangıç
   │  haritada rota seçimi (dallanan yollar)
   ▼
[savaş] [olay] [Tapınak] [savaş] [Karanlık Sunak] ...
   ▼
BÖLÜM 1 BOSS
   │  ikinci yol
   ▼
[savaş] [olay] ...
   ▼
SON BOSS → o kahramanla oyun biter
```

- **Dünya:** 8 tanrılı bir evren. 4 farklı kahramanın hikâyesi oynanır **[Karar]**.
- **Bosslar:** Toplam 8 boss var **[Karar]**. Her kahramanın kendi 2 bossu var ve bu 8 boss, 8 tanrıdır **[Öneri]**. Bu, sohbette "4 kahraman × 2 boss" ve "bosslar tanrılar" şeklinde okunup itiraz edilmeyen yorumdur.
- **Irk = kahraman.** "Irk", kahramanların güçlerinin farklı olduğunu göstermek için var. Hikâye sonradan eklenebilir; asıl amaç farklı mekanikler **[Karar]**.

### Temel savaş kuralları [Öneri]

Kahraman mekanikleri bu temel kuralları esnetir, o yüzden önce bunlar tanımlanıyor:

- Her tur başında **3 mana** gelir ve **5 kart** çekilir.
- Kullanılmayan mana tur sonunda **yanar**.
- Tur sonunda elde kalan kartlar atılır.
- **Kalkan** gelen hasarı karşılar ve senin tur başında sıfırlanır.
- Düşmanlar bir sonraki hamlelerini (saldırı, savunma, büyü) önceden gösterir.
- Can savaştan savaşa taşınır. Savaş sonunda 3 karttan biri desteye eklenebilir.
- Ayrı bir "kart yükseltme" sistemi **yoktur**. Yükseltme = Holy ya da Corrupted (bkz. §9).

## 3. Hedefler, hedef olmayanlar, kaçınılacaklar

**Hedefler**
- 4 kahraman var ve her biri ilk birkaç turda bile kendine özgü hissettiriyor.
- Her kahramanın içinde en az iki farklı build yolu var.
- Holy/Corrupted her oyunda gerçek bir "risk alayım mı?" kararı yaratıyor.
- Sistem telefonda okunabilir ve kolay öğrenilir.

**Hedef olmayanlar (bu belgenin kapsamı dışında)**
- Android oyununu yapmak, motor/teknoloji seçimi. Bu, bu tasarımın arkasından gelen ayrı bir iş.
- Kahramanların tüm kart listeleri ve kesin sayılar.
- Normal düşmanların, harita üretiminin ve 8 bossun ayrıntılı tasarımı.
- Hikâye, tanrıların ve kahramanların geçmişi.
- Tanrıya göre değişen Holy/Corrupted etkileri (bilerek elendi, bkz. §5).
- PvP.

**Kaçınılacaklar (çalışsa bile başarısızlık sayılır)**
- Zayıf ya da sıkıcı bir kahraman. Oyuncu hedef için 4'ünü de oynamak zorunda.
- Corrupted'ın her zaman doğru seçim olması, ya da hiçbir zaman seçilmemesi.
- Holy/Corrupted'ın kahramanın kimliğini silmesi. Bu güçlendirmeler kartı **güçlendirir**, kartın **ne yaptığını değiştirmez**.
- Telefon ekranında okunamayacak kadar çok anahtar kelime ve uzun kart metni.

## 4. Kısıtlar

- **Mobil ekran:** Kart metni kısa olmalı. Bir kartta en fazla 1–2 anahtar kelime olmalı **[Öneri]**.
- **Kahraman başına tek güç türü** (bkz. §5). Ortak havuz dışında bir kahramanın kartları kendi türünün dışına çıkmaz.
- **Holy/Corrupted iki sabit tür** ve her kahramanda aynı kuralla çalışır **[Karar]**.

## 5. Değerlendirilen yollar

### 5.1 Holy/Corrupted nereden gelir

| Yol | Ne demek | Artı | Eksi |
|---|---|---|---|
| **1. İki sabit tür** ✅ | Holy ve Corrupted her kahramanda aynı mantıkla çalışır. Tanrılar boss ve hikâye olarak kalır. | Sade, mobilde kolay anlaşılır, tasarlaması hızlı. | Daha az build çeşidi. |
| 2. Tanrıya göre değişen | Her tanrı kendine özgü bir Holy/Corrupted etkisi verir. | Çok fazla build çeşidi, dünya ile mekanik bağlanır. | Tasarım ve denge işi katlanır, öğrenilecek şey artar. |

**Seçilen: 1 [Karar].**

### 5.2 Güç türleri kahramanlara nasıl dağıtılır

| Yol | Ne demek | Artı | Eksi |
|---|---|---|---|
| **A. Her kahramana tek tür** ✅ | Her kahramanın tek bir güç türü var. | Kimlikler net, denge en kolay, mobilde kolay öğrenilir. | Aynı kahramanla build çeşidi yalnızca kartlardan ve Holy/Corrupted'dan gelir. |
| B. Ana + yan tür | Her türün bir kahramanda ana, bir başkasında yan tür olması. | Aynı kahramanla bambaşka build'ler. | Kahraman başına daha çok kart, daha fazla denge işi. |
| C. Herkes 4 türü kullanır | Farkı yalnızca mekanik yaratır. | En çok kombinasyon. | Kahramanlar birbirine benzer. Erken elendi. |

**Seçilen: A.** Seçim, "en stabil hangisiyse" ölçütüyle bana bırakıldı **[Karar]**. A'yı seçtim, çünkü etkileşim sayısı en az ve dengesi en kolay olan yol bu **[Öneri]**.

**Geleceğe açık kapı:** A'daki türler, B'deki ana türlerle birebir aynı. İleride yan tür eklenmek istenirse mevcut tasarım bozulmaz. Bunun yerine şimdilik küçük bir tür karışımını ortak havuz sağlıyor (bkz. §8).

## 6. Güç türleri

Oyunda 4 güç türü var: **Fiziksel, Zehir, Void, Zihinsel** **[Karar]**. Ne yaptıkları **[Öneri]**:

| Tür | Ne yapar | Kalkana takılır mı? |
|---|---|---|
| **Fiziksel** | Anında, düz hasar. | Evet |
| **Zehir** | Düşmana *Zehir X* birikir. Düşmanın her tur başında X hasar verir, sonra X bir azalır. Yavaş ama durdurması zor. | Hayır |
| **Void** | Anında, büyük hasar. Pahalıdır. Void kartlarının çoğu **Boşluğa Düşer**: oynandıktan sonra o savaş boyunca desteye geri dönmez. | Hayır |
| **Zihinsel** | Önce kontrol, sonra hasar. Durum etkileri uygular (aşağıda). Hasarı düşüktür. | Evet |

**Zihinsel durum etkileri [Öneri]:**
- **Zayıflık X:** Düşman X tur boyunca %25 daha az hasar verir.
- **Sersemlik:** Düşmanın bir sonraki hamlesi iptal olur. Aynı düşman art arda iki tur sersemletilemez.

Void ile Zehir'in ikisi de kalkanı deler. Aralarındaki fark zamanlama: Void anında ve kesin vurur ama pahalıdır ve tek kullanımlıktır, Zehir ucuzdur ama zamanla öldürür.

**Zehir kartlarının doğrudan vuruşu [Öneri]:** Zehir kartlarında küçük bir doğrudan hasar olabilir (örneğin Bıçak Yağmuru'nun 2'lik vuruşları). Bu doğrudan hasar Fiziksel gibi kalkana **takılır**. Kalkanı delen yalnızca düşmanda biriken Zehir'in kendisidir.

## 7. Kahramanlar

İsimler geçicidir **[Öneri]**. Mekanik fikirlerinin hepsi sizden geldi **[Karar]**: mana biriktirip saldırmak, daha fazla saldırı, güçlü saldırı, pahalı bir kartla gizlenmek, daha az hasar alıp kartları savunmada kullanmak, manayı artırıp daha çok yetenek kullanmak. Bu 6 fikir 4 kahramanda toplandı **[Öneri]**: mana biriktirme, manayı artırma ve güçlü saldırı tek bir kahramanda (Mana) birleşti.

Her kahramanın **tek bir pasifi** var. Telefonda akılda tutması kolay olsun diye **[Öneri]**.

### 7.1 Savunmacı — Fiziksel

**Kimlik:** Daha az hasar alır, kartlarını savunmada kullanır ve savunmasını saldırıya çevirir.

**Pasif — Sağlam Duruş:** Kalkanın tur başında tamamen gitmez, yarısı (aşağı yuvarlanır) kalır.

**Örnek kartlar:**
| Kart | Mana | Etki |
|---|---|---|
| Siperlen | 1 | 6 Kalkan |
| Kalkan Darbesi | 1 | Mevcut Kalkanın kadar Fiziksel hasar. Kalkan harcanmaz. |
| Karşılık | 2 | Düşmanın bu turki saldırılarından tamamen blokladığın her biri için, saldırana 5 Fiziksel hasar |

Not: Sağlam Duruş ile Kalkan Darbesi birlikte en hızlı büyüyebilecek ikili. Testte ilk bakılacak denge noktası burası.
| Demir Duvar | 2 | 12 Kalkan |

**Build yolları:**
- **Duvar:** Kalkan biriktir, Kalkan Darbesi ile bitir.
- **Diken:** Karşılık kartlarıyla vurulunca vur.

**Zayıf yanı:** Yavaş öldürür. Kalkanı delen saldırılara karşı savunmasız.

**Bossları neyi sınamalı:** "Sadece saklanmak yetmez." Örneğin kalkanı delen ya da her tur güçlenen bir boss.

### 7.2 Çok Saldıran — Zehir

**Kimlik:** Çok sayıda küçük ve ucuz saldırı yapar. Her vuruş zehir biriktirir; asıl hasar zehirden gelir.

**Pasif — Zehirli Uç:** Her vuruş düşmana 1 Zehir ekler. Çok vuruşlu kartlarda her vuruş ayrı sayılır.

**Örnek kartlar:**
| Kart | Mana | Etki |
|---|---|---|
| Hızlı Kesik | 0 | 2 hasar |
| Bıçak Yağmuru | 1 | 3 kez 2 hasar (pasifle +3 Zehir) |
| Zehir Sür | 1 | Düşmana 4 Zehir |
| Son Damla | 2 | Düşmandaki Zehir kadar anında hasar, sonra Zehir sıfırlanır |

**Build yolları:**
- **Fırtına:** Çok sayıda 0–1 manalık kart, turda çok vuruş.
- **Salgın:** Az vuruş, zehri büyüten kartlar, Son Damla ile bitir.

**Zayıf yanı:** Tek tek vuruşları küçük. Her vuruşta hasar yansıtan ya da zehir temizleyen düşmanlara karşı zorlanır.

**Bossları neyi sınamalı:** Vuruş başına bedel ödeten (diken) ya da zehri temizleyen bir boss.

### 7.3 Gölge — Zihinsel

**Kimlik:** Pahalı bir kartla düşmandan gizlenir, sonra pusudan vurur. Düşmanın kafasını karıştırıp hamlelerini bozar.

**Gizli durumu:** Gizliyken düşman saldırıları seni bulamaz (ıskalar). Yalnızca saldırılar ıskalar; düşmanın saldırı olmayan hamleleri (kendini güçlendirme, sana durum etkisi uygulama) çalışmaya devam eder. Gizlilik, bir sonraki turunda ilk saldırını yaptığında biter. "Gizliysen" diyen kartlar, gizlilik bitmeden önce kontrol edilir.

**Pasif — Pusu:** Gizliyken yaptığın ilk saldırı 2 kat hasar verir.

**Örnek kartlar:**
| Kart | Mana | Etki |
|---|---|---|
| Gölgelere Karış | 3 | Gizli olursun. (İmza kartı, başlangıç destesinde. Bütün turu harcar.) |
| Gölge Hançeri | 1 | 6 Zihinsel hasar. Gizliysen 1 mana geri kazan. |
| Zihin Bulandır | 1 | 4 Zihinsel hasar, 2 Zayıflık |
| Kafa Karışıklığı | 2 | Sersemlik |

**Sıralama örneği:** 1. turda Gölgelere Karış (3 mana) oynanır → düşmanın saldırısı ıskalar → 2. turda ilk saldırı Pusu ile 2 kat vurur ve gizlilik biter.

**Build yolları:**
- **Pusucu:** Gizlen-vur döngüsü. Ucuz gizlenme kartları ve pusu çarpanlarıyla.
- **Akıl Oyunu:** Zayıflık ve Sersemlik ile düşmanı neredeyse hiç vuramaz hale getirmek.

**Zayıf yanı:** Gizlendiği turda hasar veremez. Gizliliği bozan ya da alan saldırısı yapan düşmanlara karşı zorlanır.

**Bossları neyi sınamalı:** Gizliliği açığa çıkaran ya da oyuncu gizlenirken güç toplayan bir boss.

### 7.4 Mana — Void

**Kimlik:** Manasını biriktirir ve büyütür. Ya beklediği turların sonunda tek bir dev vuruş yapar ya da büyüyen manasıyla her tur çok sayıda yetenek kullanır.

**Pasif — Birikim:** Tur sonunda kullanılmayan mana yanmaz, Birikim'e geçer. Birikim en fazla 10 olabilir ve mana gibi harcanır. Kart oynarken önce o turun manası, sonra Birikim harcanır. X manalı kartlarda X, turun manası ile Birikim'in toplamı kadar olabilir. Savaş bitince Birikim sıfırlanır.

**Örnek kartlar:**
| Kart | Mana | Etki |
|---|---|---|
| Kıvılcım | 1 | 5 Void hasar |
| Genişle | 2 | Bu savaş boyunca her tur +1 mana. Boşluğa Düşer. |
| Yarık | X | Harcanan her mana için 4 Void hasar. Boşluğa Düşer. |
| Kara Delik | 6 | 30 Void hasar. Boşluğa Düşer. |

**Build yolları:**
- **Patlama:** Birkaç tur biriktir, Kara Delik ya da Yarık ile tek büyük vuruş yap.
- **Akış:** Genişle ile manayı büyüt, her tur çok yetenek kullan.

**Zayıf yanı:** Beklerken savunmasız kalır. İlk turları yavaştır.

**Bossları neyi sınamalı:** "Ne kadar bekleyebilirim?" Örneğin her tur hasarı artan ya da Birikim'i çalan bir boss.

### 7.5 Başlangıç destesi [Öneri]

10 kart: 3 beyaz Vuruş (6 Fiziksel hasar, 1 mana), 3 beyaz Siper (5 Kalkan, 1 mana), 4 kahraman kartı. Kahraman kartlarından biri imza kartıdır; örneğin Gölge'de Gölgelere Karış.

Savunmacı dışındaki kahramanların savunması başta beyaz Siper kartlarından gelir.

## 8. Ortak kart havuzu (beyaz)

- Küçük bir ortak havuz var ve ortak kartlar **beyaz** **[Karar]**.
- Havuzdaki kartların çoğu **işlevsellik** kartı: kart çekme, mana, deste düzenleme, kart saklama, tekrarlama **[Karar]**. Geri kalanı, her güç türünden birer zayıf temel kart **[Öneri]**.
- Havuzdaki her kart Holy ya da Corrupted yapılarak geliştirilebilir **[Karar]**. Her beyaz kartın bir ana sayısı vardır, böylece Holy/Corrupted her kartta işe yarar **[Öneri]**.
- **Kural [Öneri]:** Beyaz bir kart, aynı manaya mal olan kahraman kartından daha zayıf olmalı. Beyaz kartlar destenin boşluklarını doldurur ve kombinasyonları birbirine bağlar, ama kahramanın kimliğini taşımaz.
- **Neden:** Ortak havuz, B yolunun faydasının (başka türe biraz kayabilmek) küçük ve kontrollü halini sağlar. Böylece kahramanın kimliği bozulmaz.
- "Boşluğa Düşer" yalnızca Void'e özgü değildir, bazı beyaz kartlarda da bulunur.

Aşağıdaki tablolarda **kalın** yazılan sayı, kartın ana sayısıdır. Holy ve Corrupted sütunları yalnızca değişen kısmı gösterir.

### 8.1 İşlevsellik kartları [Öneri]

| Kart | Mana | Normal | Holy | Corrupted |
|---|---|---|---|---|
| Hazırlık | 1 | **2** kart çek | 3 kart çek | 4 kart çek + Lanet |
| Nefes | 0 | Bu tur **+1** mana. Boşluğa Düşer. | +2 mana | +3 mana + Kan |
| Sakla | 1 | Tur sonunda elinden **1** kartı bir sonraki tura sakla | 2 kart | 3 kart + Kan |
| Ayıkla | 1 | Elinden **1** kart seç, o savaş boyunca Boşluğa Düşer. 1 kart çek. | 2 kart seç | 3 kart seç + Kışkırtma |
| Ara | 1 | Çekme destenin en üstündeki **3** karta bak, 1'ini eline al | 5 karta bak | 6 karta bak + Lanet |
| Geri Çağır | 1 | Atılan kartlardan **1**'ini eline al | 2 kart | 3 kart + Mühür |
| Yankı | 2 | Bu tur oynadığın sonraki **1** kart (0–1 manalık) bir kez daha etki eder | Sonraki 2 kart | Sonraki 3 kart + Lanet |
| Hazır Ol | 1 | **4** Kalkan, 1 kart çek | 6 Kalkan | 8 Kalkan + Mühür |
| İlk Yardım | 1 | **4** can kazan. Boşluğa Düşer. | 6 can | 8 can + Kışkırtma |

Yankı yalnızca 0–1 manalık kartları tekrarlatır. Böylece Kara Delik gibi pahalı kartlar ikiye katlanamaz.

### 8.2 Temel kartlar [Öneri]

Her güç türünden bir zayıf kart. Vuruş ve Siper başlangıç destesinde de var (bkz. §7.5).

| Kart | Tür | Mana | Normal | Holy | Corrupted |
|---|---|---|---|---|---|
| Vuruş | Fiziksel | 1 | **6** hasar | 9 hasar | 12 hasar + Kan |
| Siper | — | 1 | **5** Kalkan | 8 Kalkan | 10 Kalkan + Lanet |
| Zehirli Diken | Zehir | 1 | **3** Zehir | 5 Zehir | 6 Zehir + Kan |
| Sarsma | Zihinsel | 1 | 3 hasar, **1** Zayıflık | 2 Zayıflık | 3 Zayıflık + Kışkırtma |
| Boşluk Kıvılcımı | Void | 2 | **7** hasar. Boşluğa Düşer. | 11 hasar | 14 hasar + Mühür |

### 8.3 Aynı kart, farklı kahraman [Öneri]

Aynı beyaz kart her kahramanda başka bir işe yarar. Bu da kahramanın kimliğini bozmadan build çeşidi yaratır:
- **Nefes:** Mana kahramanında fazladan gelen mana Birikim'e geçer.
- **Yankı:** Çok Saldıran'ın ucuz çok vuruşlu kartlarını tekrarlatır. İki kez etki eden Bıçak Yağmuru 6 vuruş ve 6 Zehir demek.
- **Sakla:** Gölge, Gölgelere Karış'ı doğru tura saklayabilir.
- **Hazır Ol ve Siper:** Savunmacı'da kalkanın yarısı sonraki tura kaldığı için daha değerli.
- **Ayıkla:** Corrupted kartların eklediği Lanet kartlarını temizler. Corrupted ağırlıklı oynayan biri için çok değerli.

## 9. Holy ve Corrupted

### 9.1 Temel kurallar

- İki sabit tür vardır ve her kahramanda aynı kuralla çalışır **[Karar]**.
- **Holy:** Kart biraz daha iyi olur. Bedeli yoktur **[Karar]**.
- **Corrupted:** Kart çok daha güçlü olur ama bir engel ya da olumsuz etki getirir **[Karar]**.
- Her kart, beyaz kartlar dahil, Holy ya da Corrupted olabilir **[Öneri]**.
- Bir kart **ya** Holy **ya** Corrupted olur, ikisi birden olmaz. Seçim o oyun boyunca kalıcıdır **[Öneri]**.
- **Ana sayı [Öneri]:** Her kartın tek bir ana sayısı vardır ve kart tasarlanırken işaretlenir. Holy ve Corrupted yalnızca bu sayıyı büyütür. Örneğin Zihin Bulandır'da (4 hasar, 2 Zayıflık) ana sayı hasarsa, Holy hali 6 hasar ve 2 Zayıflık olur. Çok vuruşlu kartlarda ana sayı vuruş başına hasardır; vuruş sayısı değişmez.
- **Ana sayısı 1 olan kartlar [Öneri]:** Holy bu sayıyı 2, Corrupted 3 yapar. Normal kural uygulansaydı (1 × 1,5 yukarı yuvarlanınca 2, 1 × 2 de 2) Holy ile Corrupted aynı sonucu verirdi.

### 9.2 Nereden gelir [Öneri]

Haritada iki özel durak vardır:
- **Tapınak:** Destendeki bir kartı Holy yap.
- **Karanlık Sunak:** Destendeki bir kartı Corrupted yap.

Böylece iyi/kötü seçimi rota seçimine bağlanır. Oyuncu hangi yoldan gideceğini seçerken neye dönüşmek istediğini de seçmiş olur. Bir haritada kaç durak olacağı geliştiriciye kalır (bkz. §11).

### 9.3 Holy kuralı [Öneri]

- Kartın ana sayısı (hasar, Kalkan, Zehir vb.) **×1,5** olur, yukarı yuvarlanır.
- Ana sayısı olmayan kartlarda (örneğin Gölgelere Karış) mana bedeli **1 azalır** (en az 0).

### 9.4 Corrupted kuralı [Öneri]

- Kartın ana sayısı **×2** olur.
- Ana sayısı olmayan kartlarda mana bedeli **2 azalır** (en az 0).
- Kart, oynandığında bir **Bedel** öder. Her kartın Corrupted bedeli tasarımda sabittir ve oyuncu kartı Corrupted yapmadan önce bedeli görür.

**4 bedel türü:**

| Bedel | Tür | Etki |
|---|---|---|
| **Lanet** | Engel | Oynayınca, çekme destene o savaşa özel, oynanamaz bir Lanet kartı karıştırılır. Çekilince elde yer kaplar, tur sonunda atılır. |
| **Mühür** | Engel | Oynayınca bir sonraki tura 1 eksik manayla başlarsın. |
| **Kan** | Olumsuz | Oynayınca 3 can kaybedersin. |
| **Kışkırtma** | Olumsuz | Oynayınca düşmanın saldırıları o savaş boyunca +1 hasar kazanır. Birikir. |

**Tasarım ilkesi [Öneri]:** Bedel, o kahramanı gerçekten acıtmalı. Örneğin Mana kahramanında Mühür, Savunmacı'da Kışkırtma. Böylece Corrupted her zaman doğru seçim olmaz.

**İkinci ilke [Öneri]:** Bedel, kartın kazandırdığını tamamen geri almamalı. Yoksa Corrupted hali Holy halinden kötü olur. Örneğin can kazandıran İlk Yardım'a Kan verilmez. Mana veren Nefes'e de Mühür verilmez, çünkü sonraki tur kaybedilen mana kazancı silerdi. Beyaz kartlar her kahramanda kullanıldığı için bedelleri herhangi bir kahramanı hedef almaz.

### 9.5 Örnekler

| Kart | Normal | Holy | Corrupted |
|---|---|---|---|
| Bıçak Yağmuru | 3 × 2 hasar | 3 × 3 hasar | 3 × 4 hasar + Kan |
| Siper (beyaz) | 5 Kalkan | 8 Kalkan | 10 Kalkan + Lanet |
| Gölgelere Karış | 3 mana | 2 mana | 1 mana + Kışkırtma |
| Kara Delik | 30 hasar | 45 hasar | 60 hasar + Mühür |

## 10. Renkler ve okunabilirlik

- Ortak kartlar **beyaz**, Holy kartlar **sarı**, Corrupted kartlar **siyah** **[Karar]**.
- Bir oyunda tek kahraman oynandığı için destede en fazla 4 kart rengi bulunur: beyaz, kahramanın rengi, sarı, siyah **[Öneri]**.
- Kahramanların kart renkleri henüz belli değil. Sarı, siyah ve beyazdan net şekilde ayrılmalılar.
- Güç türleri renkle değil **simgeyle** gösterilsin **[Öneri]**, çünkü kart rengi zaten Holy/Corrupted durumunu anlatıyor. Örnek simgeler: kılıç (Fiziksel), damla (Zehir), girdap (Void), göz (Zihinsel).

## 11. Geliştiriciye kalanlar

- Tüm kart listeleri (kahraman başına yaklaşık 25–35 kart) ve kesin sayılar.
- Can, düşman güçleri, kart ödül oranları.
- Bir haritada kaç Tapınak ve Karanlık Sunak olacağı ve nerelerde duracakları.
- Bir savaşta birden çok düşman olduğunda hedefleme kuralları.
- Bossların ayrıntılı tasarımı (§7'deki "neyi sınamalı" ilkelerine uyarak).
- Düşmanların oyuncuya durum etkisi uygulayıp uygulamayacağı.
- Teknoloji ve motor seçimi (bu belgenin arkasından gelen ayrı iş).

## 12. Sonra konuşulacak açık konular

- Kahramanlar baştan mı açık, yoksa sırayla mı açılıyor?
- Kahramanların kart renkleri.
- Tanrıların, bossların ve kahramanların hikâyesi.
