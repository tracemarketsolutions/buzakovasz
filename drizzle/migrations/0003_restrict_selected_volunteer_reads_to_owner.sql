ALTER POLICY "Profiles are publicly viewable" ON public.profiles TO authenticated USING ((select auth.uid()) = user_id);
ALTER POLICY "Commitments are publicly viewable" ON public.rescue_commitments TO authenticated USING ((select auth.uid()) = user_id);
ALTER POLICY "History is publicly viewable" ON public.rescue_history TO authenticated USING ((select auth.uid()) = user_id);