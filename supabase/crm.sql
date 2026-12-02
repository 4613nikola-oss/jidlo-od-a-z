-- ════════════════════════════════════════════════════════════════
--  CRM pro účty v appce Jídlo od A–Z (Supabase)
--  Spuštění: Supabase → SQL Editor → nový dotaz → vložit celý soubor → Run
--  Bezpečné spustit znovu. Přehledy (crm_*) vidí JEN majitelka v Supabase –
--  přes appku ani web se k nim nikdo nedostane.
-- ════════════════════════════════════════════════════════════════

-- ─────────────── 7) EVIDENCE GDPR ───────────────
-- Co se s účtem dělo: registrace, souhlas s e-maily ano/ne, stažení dat, smazání účtu
CREATE TABLE IF NOT EXISTS public.gdpr_udalosti (
  id       bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id  uuid REFERENCES auth.users (id) ON DELETE SET NULL,
  email    text,
  udalost  text NOT NULL CHECK (udalost IN ('registrace', 'souhlas_emaily_ano', 'souhlas_emaily_ne', 'stazeni_dat', 'smazani_uctu')),
  kdy      timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.gdpr_udalosti ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.gdpr_udalosti FROM anon, authenticated;
GRANT INSERT ON public.gdpr_udalosti TO authenticated;
GRANT USAGE ON SEQUENCE public.gdpr_udalosti_id_seq TO authenticated;
DROP POLICY IF EXISTS "gdpr - zapis vlastni udalosti" ON public.gdpr_udalosti;
-- přihlášený může zapsat jen svou událost a jen tyhle tři (registraci a smazání zapisuje databáze sama)
CREATE POLICY "gdpr - zapis vlastni udalosti" ON public.gdpr_udalosti FOR INSERT TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()) AND udalost IN ('souhlas_emaily_ano', 'souhlas_emaily_ne', 'stazeni_dat'));

-- registrace se zapíše sama, když vznikne nový účet
CREATE OR REPLACE FUNCTION public.zapis_registraci() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  INSERT INTO public.gdpr_udalosti (user_id, email, udalost) VALUES (NEW.id, NEW.email, 'registrace');
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS po_registraci ON auth.users;
CREATE TRIGGER po_registraci AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.zapis_registraci();

-- smazání účtu: nejdřív zápis do evidence, pak smazání (nahrazuje původní funkci)
CREATE OR REPLACE FUNCTION public.smazat_ucet() RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Nejsi přihlášen/a'; END IF;
  INSERT INTO public.gdpr_udalosti (user_id, email, udalost)
    SELECT id, email, 'smazani_uctu' FROM auth.users WHERE id = auth.uid();
  DELETE FROM auth.users WHERE id = auth.uid();
END;
$$;
REVOKE ALL ON FUNCTION public.smazat_ucet() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.smazat_ucet() TO authenticated;

-- ─────────────── 6) ZPĚTNÁ VAZBA ───────────────
-- „Jak se ti líbí appka?“ – může poslat kdokoli (i bez účtu), číst ji může jen majitelka
CREATE TABLE IF NOT EXISTS public.zpetna_vazba (
  id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id    uuid DEFAULT auth.uid() REFERENCES auth.users (id) ON DELETE SET NULL,
  hodnoceni  integer NOT NULL CHECK (hodnoceni BETWEEN 1 AND 5),
  text       text CHECK (char_length(text) <= 1000),
  kdy        timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.zpetna_vazba ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.zpetna_vazba FROM anon, authenticated;
GRANT INSERT ON public.zpetna_vazba TO anon, authenticated;
GRANT USAGE ON SEQUENCE public.zpetna_vazba_id_seq TO anon, authenticated;
DROP POLICY IF EXISTS "zpetna vazba - poslat" ON public.zpetna_vazba;
CREATE POLICY "zpetna vazba - poslat" ON public.zpetna_vazba FOR INSERT TO anon, authenticated
  WITH CHECK (user_id IS NULL OR user_id = (SELECT auth.uid()));

-- ─────────────── 1) PŘEHLED UŽIVATELŮ ───────────────
-- Data z appky jsou v uzivatelska_data.data (JSON): profile, stamps (suroviny), sbirka, fav, emaily
CREATE OR REPLACE VIEW public.crm_prehled AS
SELECT
  u.email,
  u.created_at                                         AS registrace,
  u.last_sign_in_at                                    AS posledni_prihlaseni,
  CASE d.data -> 'profile' ->> 'goal' WHEN 'hubnout' THEN 'Fit' WHEN 'nabrat' THEN 'Svaly' WHEN 'udrzet' THEN 'Normal' END AS cil,
  (SELECT string_agg(x, ', ') FROM jsonb_array_elements_text(
     CASE WHEN jsonb_typeof(d.data -> 'profile' -> 'diet') = 'array' THEN d.data -> 'profile' -> 'diet' ELSE '[]' END) x) AS jidelnicek,
  (SELECT count(*) FROM jsonb_array_elements(
     CASE WHEN jsonb_typeof(d.data -> 'stamps') = 'array' THEN d.data -> 'stamps' ELSE '[]' END) s WHERE s ->> 'typ' = 'recept') AS uvarenych_jidel,
  (SELECT count(*) FROM jsonb_array_elements(
     CASE WHEN jsonb_typeof(d.data -> 'stamps') = 'array' THEN d.data -> 'stamps' ELSE '[]' END) s WHERE s ->> 'typ' = 'recept') / 5 AS plnych_hrncu,
  (SELECT max(s ->> 'datum') FROM jsonb_array_elements(
     CASE WHEN jsonb_typeof(d.data -> 'stamps') = 'array' THEN d.data -> 'stamps' ELSE '[]' END) s WHERE s ->> 'typ' = 'recept') AS naposledy_uvareno,
  CASE WHEN jsonb_typeof(d.data -> 'sbirka') = 'array' THEN jsonb_array_length(d.data -> 'sbirka') ELSE 0 END AS receptu_ve_sbirce,
  CASE WHEN jsonb_typeof(d.data -> 'fav') = 'array' THEN jsonb_array_length(d.data -> 'fav') ELSE 0 END AS oblibenych,
  coalesce((d.data -> 'emaily' ->> 'souhlas')::boolean, false) AS souhlas_emaily,
  d.upraveno                                           AS data_zmenena
FROM auth.users u
LEFT JOIN public.uzivatelska_data d ON d.user_id = u.id
ORDER BY u.created_at DESC;

-- ─────────────── 2) STATISTIKY (bez jmen) ───────────────
CREATE OR REPLACE VIEW public.crm_statistiky AS
SELECT
  count(*)                                                        AS uzivatelu_celkem,
  count(*) FILTER (WHERE registrace >= now() - interval '7 days')  AS novych_za_tyden,
  count(*) FILTER (WHERE registrace >= now() - interval '30 days') AS novych_za_mesic,
  count(*) FILTER (WHERE data_zmenena >= now() - interval '7 days') AS aktivnich_za_tyden,
  count(*) FILTER (WHERE cil = 'Fit')                              AS cil_fit,
  count(*) FILTER (WHERE cil = 'Normal')                           AS cil_normal,
  count(*) FILTER (WHERE cil = 'Svaly')                            AS cil_svaly,
  coalesce(sum(uvarenych_jidel), 0)                                AS uvarenych_jidel_celkem,
  coalesce(sum(plnych_hrncu), 0)                                   AS plnych_hrncu_celkem,
  count(*) FILTER (WHERE souhlas_emaily)                           AS se_souhlasem_emaily,
  (SELECT round(avg(hodnoceni), 1) FROM public.zpetna_vazba)       AS prumerne_hodnoceni,
  (SELECT count(*) FROM public.zpetna_vazba)                       AS zpetnych_vazeb
FROM public.crm_prehled;

-- nejoblíbenější recepty (srdíčka) a nejvařenější recepty (hrnec)
CREATE OR REPLACE VIEW public.crm_oblibene_recepty AS
SELECT f.recept, count(*) AS srdicek
FROM public.uzivatelska_data d,
     jsonb_array_elements_text(CASE WHEN jsonb_typeof(d.data -> 'fav') = 'array' THEN d.data -> 'fav' ELSE '[]' END) AS f(recept)
GROUP BY f.recept ORDER BY srdicek DESC;

CREATE OR REPLACE VIEW public.crm_varene_recepty AS
SELECT s ->> 'popis' AS recept, count(*) AS uvareno
FROM public.uzivatelska_data d,
     jsonb_array_elements(CASE WHEN jsonb_typeof(d.data -> 'stamps') = 'array' THEN d.data -> 'stamps' ELSE '[]' END) s
WHERE s ->> 'typ' = 'recept'
GROUP BY s ->> 'popis' ORDER BY uvareno DESC;

-- ─────────────── 3) + 5) SEGMENTY ───────────────
-- kolik lidí je v každé skupině; e-maily jen u těch, kdo dali souhlas s e-maily
CREATE OR REPLACE VIEW public.crm_segmenty AS
WITH s AS (
  SELECT 'Fit (hubnutí)' AS segment, email, souhlas_emaily FROM public.crm_prehled WHERE cil = 'Fit'
  UNION ALL SELECT 'Normal (udržení)', email, souhlas_emaily FROM public.crm_prehled WHERE cil = 'Normal'
  UNION ALL SELECT 'Svaly (nabírání)', email, souhlas_emaily FROM public.crm_prehled WHERE cil = 'Svaly'
  UNION ALL SELECT 'Vegetariáni', email, souhlas_emaily FROM public.crm_prehled WHERE jidelnicek LIKE '%vege%'
  UNION ALL SELECT 'Bez lepku', email, souhlas_emaily FROM public.crm_prehled WHERE jidelnicek LIKE '%bezlepku%'
  UNION ALL SELECT 'Bez mléka', email, souhlas_emaily FROM public.crm_prehled WHERE jidelnicek LIKE '%bezmleka%'
  UNION ALL SELECT 'Noví (7 dní)', email, souhlas_emaily FROM public.crm_prehled WHERE registrace >= now() - interval '7 days'
  UNION ALL SELECT 'Nevaří 14+ dní', email, souhlas_emaily FROM public.crm_prehled
    WHERE naposledy_uvareno IS NULL OR naposledy_uvareno::date < current_date - 14
)
SELECT segment, count(*) AS lidi, count(*) FILTER (WHERE souhlas_emaily) AS se_souhlasem,
       string_agg(email, ', ') FILTER (WHERE souhlas_emaily) AS emaily_se_souhlasem
FROM s GROUP BY segment ORDER BY segment;

-- přehledy nesmí být vidět přes appku ani web – jen v Supabase (majitelka)
REVOKE ALL ON public.crm_prehled, public.crm_statistiky, public.crm_oblibene_recepty, public.crm_varene_recepty, public.crm_segmenty FROM PUBLIC, anon, authenticated;
