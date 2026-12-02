# Jídlo od A–Z

Webová appka značky **Niky's Kitchen**: spočítá, kolik toho denně sníst, rozdělí to do jídel, najde recepty podle toho, co máš v ledničce, a sestaví nákupní seznam. Česky, brzy i anglicky.

**Živá appka:** https://4613nikola-oss.github.io/jidlo-od-a-z/
**Web Niky's Kitchen:** https://4613nikola-oss.github.io/nikys-kitchen-web/
**Docker obraz:** [nikolapaluskova/jidlo-od-a-z](https://hub.docker.com/r/nikolapaluskova/jidlo-od-a-z)

![Appka Jídlo od A–Z: plán dne a lednička v mobilu, vlevo recept na webu Niky's Kitchen](docs/ukazky/ukazka-appka.webp)

## Jaký problém to řeší

Hodně lidí chce jíst zdravě, ale v praxi narazí na tohle:

- **Neví, kolik toho sníst.** Kalkulačka jim dá číslo v kcal, ale už neřekne, co si z toho dát k obědu.
- **Nemají čas.** Po práci nebo tréninku nechtějí složité recepty ani extra nákup.
- **Zapisování jídel je otravné.** Počítat a zapisovat každé sousto zabere čas a často vede k výčitkám, proto s tím hodně lidí brzy skončí.
- **Rady jsou roztroušené** po webech, appkách a sociálních sítích a často si odporují.

**Na co to je:** dát jednu jasnou odpověď na otázku *„co mám dnes jíst a kolik“*, a to bez zapisování a bez výčitek.

**Pro koho:** ženy i muži 18+, kteří berou zdravé jídlo jako investici do budoucna, ale nemají moc času. Chtějí zhubnout, udržet formu nebo nabrat svaly, často sportují nebo pracují na nohou.

**Čím je to jiné:**
- žádné zapisování jídel ani denní počítání, stačí jednou zadat profil,
- jeden základ receptu a tři varianty (zhubnout / udržet / nabrat), takže se pro celou rodinu vaří jednou,
- vaří se z toho, co je doma v ledničce, a nákupní seznam se sestaví sám,
- v plánu je i „sladká tečka“, protože zdravé jídlo nemá být trest,
- krátké texty s možností rozkliknout víc, čeština a angličtina, důraz na přístupnost (i pro lidi se zrakovým postižením),
- informace jen z ověřených zdrojů, bez zdravotních slibů.

## Proč si appku otevřít (a přidat na plochu)

- **Za pár minut víš, kolik toho denně sníst.** Stačí věk, výška, váha, pohyb a cíl, nic dalšího nezapisuješ.
- **Neřeší jen čísla, ale konkrétní jídla.** Rozdělí příjem na snídani, oběd, večeři a svačinu a k nim navrhne recepty a porce.
- **Uvaříš z toho, co máš doma.** Zadáš, co je v ledničce, a appka ukáže, co z toho jde uvařit a co dokoupit.
- **Nákupní seznam se sestaví sám** a vezmeš si ho do obchodu v mobilu.
- **Zdarma, bez reklam a účet je nepovinný.** Bez účtu zůstávají údaje jen v tvém prohlížeči. S účtem (kód z e-mailu) je máš v mobilu i v počítači.
- **Vaříš do Hrnce.** Za každé uvařené jídlo přibude surovina a plný hrnec odemkne nový recept.
- **Funguje jako appka v mobilu.** Přes „Přidat na plochu“ ji máš po ruce bez stahování z obchodu s aplikacemi.

## Niky's Kitchen – jak to spolu souvisí

Niky's Kitchen má tři části. Cíl je pořád stejný: ulehčit lidem zdravé stravování bez složitého počítání a bez výčitek.

| Část | Co to je | Stav |
|------|----------|------|
| 🌐 **Web s blogem** | recepty (slané, sladké, nápoje) a krátké články o výživě, česky i anglicky | online: https://4613nikola-oss.github.io/nikys-kitchen-web/ |
| 📱 **Appka Jídlo od A–Z** (tento projekt) | kalkulačka příjmu, plán jídel, recepty z ledničky, nákupní seznam | online, zdarma |
| 🛒 **Obchod** | digitální produkty: e-booky, online kuchařka, jídelní plány, kurzy | připravujeme |

**Jak na sebe navazují:** na webu najdeš recept nebo článek → v appce si spočítáš, co a kolik jíst, a uvaříš z toho, co máš doma → kdo chce víc, koupí si v obchodě hotový plán nebo e-book.

Appka bude časem přímo součástí webu. Už teď si bere recepty a články ze stejné databáze jako web (viz níže).

## Co appka umí

- **Profil** – z věku, váhy, výšky, pohybu a cíle (zhubnout / udržet / nabrat) spočítá denní příjem v kcal (rovnice Mifflin-St Jeor, jen pro dospělé 18+, nikdy pod bazální metabolismus). Karta **Můj profil** s avatarem a kroužky „Dnes zatím“ (kcal, bílkoviny, voda v procentech). Sekce „Spočítej si příjem“, „Tvoje čísla“, „Moje kuchařka“ a „Účet“ jdou sbalit.
- **Můj den** – rozdělí příjem na snídani, oběd, večeři a svačinu, navrhne recepty a počet porcí, „Mám uvařeno“, sklenice vody na kliknutí, pohled na týden a měsíc. Recepty se otevírají na webu v nové záložce.
- **Lednička** – podle surovin doma ukáže, co jde uvařit a co chybí (chybějící jedním klikem na nákup).
- **Recepty** – slané, sladké a nápoje, s hledáním, filtry a oblíbenými.
- **Nákup** – seznam z receptů, celého dne, ledničky nebo z webu (tlačítko „Přidat do nákupu“ u receptu), rozdělený podle skupin v obchodě, s odhadem ceny, tiskem, stažením a odkazy do e-shopů.
- **Moje kuchařka (Hrnec)** – s účtem za každé uvařené jídlo jedna kreslená surovina, 5 surovin = plný hrnec a nový recept do sbírky.
- **Účet (nepovinný)** – přihlášení 6místným kódem z e-mailu (Supabase v EU, e-maily přes Brevo), synchronizace mezi zařízeními, stažení dat, smazání účtu, souhlas s tipy e-mailem zvlášť.
- **Zpětná vazba** – hvězdičky 1–5 a krátký vzkaz, jde poslat i bez účtu.
- Doporučí články z blogu podle cíle a jde přidat na plochu mobilu.

> Appka nenahrazuje lékařskou ani nutriční radu.

## Ukázky

| Můj profil | Můj den | Lednička |
|---|---|---|
| ![Můj profil: avatar, cíl a kroužky kcal, bílkoviny a voda v procentech](docs/ukazky/appka-profil.webp) | ![Můj den: rozdělení příjmu do jídel a návrh receptů](docs/ukazky/appka-den.webp) | ![Lednička: vybrané suroviny a recept, který z nich uvaříš](docs/ukazky/appka-lednicka.webp) |

| Recepty | Nákup | Moje kuchařka (Hrnec) |
|---|---|---|
| ![Recepty: přehled s filtrem a hledáním](docs/ukazky/appka-recepty.webp) | ![Nákup: seznam podle skupin, odhad ceny, tisk a odkazy do e-shopů](docs/ukazky/appka-nakup.webp) | ![Hrnec: za každé uvařené jídlo jedna surovina, plný hrnec odemkne recept](docs/ukazky/appka-hrnec.webp) |

Vzhled je stejný jako na webu Niky's Kitchen: novinový a komiksový styl, vlastní ikonky místo emoji, maskot Tečka v komiksových okénkách, avatar v profilu a mikroanimace. Při odškrtnutí položky v nákupu se nakreslí fajfka a text se přeškrtne:

![Animace: odškrtnutí položek v nákupním seznamu](docs/ukazky/animace-odskrtnuti.gif)
## Odkud se berou recepty

Recepty a články jsou uložené v **databázi PostgreSQL** projektu Niky's Kitchen (repozitář `nikys-kitchen-web`). Web z nich při sestavení vyrobí soubor `api/appka.json` a appka si ho při startu stáhne.

- Appka se ukáže hned se záložními recepty z `js/data.js`. Jakmile dorazí recepty z databáze, překreslí se.
- Když se stažení nepovede (bez internetu, web neběží), zůstanou záložní recepty, takže appka funguje vždycky.
- Recepty bez kcal (Niky je ještě doplní) se v Receptech a Ledničce ukážou, ale do plánu dne se nedávají, protože se k nim nedá spočítat porce.
- Na počítači (`localhost`) appka čte recepty z webu na http://localhost:3000, jinak z https://4613nikola-oss.github.io/nikys-kitchen-web/.

![Pohled appka_recepty v databázi – recepty v podobě, jakou appka potřebuje](docs/ukazky/databaze-appka.webp)

## Technologie

HTML, CSS, čistý JavaScript (bez frameworků), `fetch` + JSON z databáze PostgreSQL, localStorage, PWA manifest, Docker + nginx. Nepovinné účty přes Supabase (EU): přihlášení kódem z e-mailu, data chrání Row Level Security, SQL je v `supabase/` (`ucty.sql` účty, `crm.sql` přehledy pro majitelku a evidence GDPR).

## Struktura

```
index.html      stránka aplikace
manifest.json   nastavení pro přidání na plochu
ikona.svg       ikona
css/app.css     vzhled
js/app.js       logika aplikace (+ načtení receptů z databáze přes web)
js/data.js      záložní recepty a články, když se databáze nenačte
supabase/       SQL pro účty (ucty.sql) a CRM (crm.sql) – spouští se v Supabase
docs/ukazky/    screenshoty do README
```

## Spuštění

```
docker compose up -d --build
```

Appka poběží na http://localhost:8080. Aby brala recepty z databáze, spusť vedle i web (`docker compose up -d` ve složce webu). Změny v HTML, CSS a JS se projeví po obnovení stránky. Zastavení: `docker compose down`.

## Větve

- `dev` – rozpracované změny
- `main` – živá appka (GitHub Pages se aktualizuje do minuty)

## Plán

- skutečné kcal u všech receptů (doplňují se v databázi)
- anglická verze
- uvítací e-maily a připomínka „nevaříš 14+ dní“ přes Brevo (jen se souhlasem)
- appka jako součást nového webu
