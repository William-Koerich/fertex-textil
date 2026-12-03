-- A loja tem um único vendedor (Fernando): não aceita um segundo perfil de vendedor
CREATE UNIQUE INDEX "fertex_profiles_um_vendedor_idx" ON "fertex_profiles" USING btree ("perfil") WHERE "fertex_profiles"."perfil" = 'vendedor';--> statement-breakpoint
-- Cadastro pelo app cria apenas compradores; pedido de cadastro como vendedor é recusado
CREATE OR REPLACE FUNCTION public.fertex_handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_perfil text := new.raw_user_meta_data ->> 'fertex_perfil';
  v_nome text := coalesce(nullif(trim(new.raw_user_meta_data ->> 'nome'), ''), split_part(new.email, '@', 1));
BEGIN
  IF v_perfil = 'vendedor' THEN
    RAISE EXCEPTION 'O cadastro de vendedores está desativado.';
  END IF;
  IF v_perfil = 'comprador' THEN
    INSERT INTO public.fertex_profiles (id, nome, perfil)
    VALUES (new.id, v_nome, 'comprador')
    ON CONFLICT (id) DO NOTHING;
  END IF;
  RETURN new;
END;
$$;
--> statement-breakpoint
REVOKE ALL ON FUNCTION public.fertex_handle_new_user() FROM public, anon, authenticated;
