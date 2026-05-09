-- SCHEMA DATABASE PER GIFT REGISTRY

-- 1. Tabella Eventi
CREATE TABLE public.events (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  creator_id UUID REFERENCES auth.users(id) NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  event_date DATE,
  shipping_address TEXT NOT NULL
);

-- 2. Tabella Regali
CREATE TABLE public.gifts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  event_id UUID REFERENCES public.events(id) ON DELETE CASCADE NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  price NUMERIC,
  url TEXT NOT NULL,
  image_url TEXT,
  status TEXT DEFAULT 'available' CHECK (status IN ('available', 'reserved', 'purchased')),
  reserved_by UUID REFERENCES auth.users(id)
);

-- ABILITAZIONE ROW LEVEL SECURITY (RLS)
ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gifts ENABLE ROW LEVEL SECURITY;

-- POLITICHE DI SICUREZZA PER EVENTI (events)
-- Chiunque può vedere gli eventi
CREATE POLICY "Chiunque può vedere gli eventi" ON public.events FOR SELECT USING (true);
-- Solo l'utente autenticato può creare i propri eventi
CREATE POLICY "Utenti possono creare i propri eventi" ON public.events FOR INSERT WITH CHECK (auth.uid() = creator_id);
-- Solo il creatore può aggiornare l'evento
CREATE POLICY "I creatori possono aggiornare l'evento" ON public.events FOR UPDATE USING (auth.uid() = creator_id);

-- POLITICHE DI SICUREZZA PER REGALI (gifts)
-- Chiunque può vedere i regali
CREATE POLICY "Chiunque può vedere i regali" ON public.gifts FOR SELECT USING (true);
-- Solo il creatore dell'evento può aggiungere o eliminare regali
CREATE POLICY "I creatori dell'evento gestiscono i regali" ON public.gifts FOR ALL USING (
  EXISTS (SELECT 1 FROM public.events WHERE id = event_id AND creator_id = auth.uid())
);
-- Gli utenti loggati possono prenotare regali o annullare la prenotazione
CREATE POLICY "Gli utenti possono prenotare regali" ON public.gifts FOR UPDATE
  USING (
    auth.role() = 'authenticated' AND (
      -- La riga corrente deve essere 'available'
      (status = 'available' AND reserved_by IS NULL)
      OR
      -- Oppure deve essere già prenotata dall'utente corrente (per poterla annullare)
      (status = 'reserved' AND reserved_by = auth.uid())
      OR
      -- Oppure l'utente è il creatore dell'evento
      EXISTS (SELECT 1 FROM public.events WHERE id = event_id AND creator_id = auth.uid())
    )
  )
  WITH CHECK (
    -- La nuova riga deve essere:
    -- 1) Prenotata dall'utente corrente
    (status = 'reserved' AND reserved_by = auth.uid())
    OR
    -- 2) Resa di nuovo disponibile
    (status = 'available' AND reserved_by IS NULL)
    OR
    -- 3) Qualsiasi cosa se è il creatore dell'evento
    EXISTS (SELECT 1 FROM public.events WHERE id = event_id AND creator_id = auth.uid())
  );
