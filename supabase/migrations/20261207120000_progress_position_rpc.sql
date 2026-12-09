-- ============================================================================
-- RUMAH QUR'AN SALIMA
-- Migration 004: RPC posisi perkembangan pribadi mahasantri
-- ============================================================================
-- Jalankan setelah migration 001 dan 002.
--
-- Mahasantri hanya boleh melihat data pribadinya. RPC ini mengembalikan
-- agregat posisi di dalam cabangnya sendiri, tanpa nama atau nilai santri lain.
-- Kohort memakai cabang mahasantri saat ini (students.branch_id), sedangkan
-- nilai pemanggil mencakup seluruh penilaiannya pada filter yang diminta.
-- ============================================================================

create or replace function public.get_my_progress_position(
  p_from date default null,
  p_to date default null,
  p_category public.assessment_category default null
)
returns table (
  "position" integer,
  total_students integer,
  average_score numeric,
  cohort_average numeric
)
language sql
stable
security definer
set search_path = ''
as $$
  with me as (
    select s.id, s.branch_id
    from public.students s
    where s.user_id = (select auth.uid())
      and s.is_active
    limit 1
  ),
  peer_scores as (
    select a.student_id, avg(a.numeric_score) as avg_score
    from public.assessments a
    join public.students st on st.id = a.student_id
    join me on me.branch_id = st.branch_id
    where a.numeric_score is not null
      and st.is_active
      and (p_from is null or a.assessment_date >= p_from)
      and (p_to is null or a.assessment_date <= p_to)
      and (p_category is null or a.category = p_category)
    group by a.student_id
  )
  select
    (
      select count(*) + 1
      from peer_scores ps
      where ps.avg_score > (
        select avg_score from peer_scores where student_id = me.id
      )
    )::integer,
    (select count(*) from peer_scores)::integer,
    (select avg_score from peer_scores where student_id = me.id),
    (select avg(avg_score) from peer_scores)
  from me
  where exists (select 1 from peer_scores where student_id = me.id);
$$;

revoke all on function public.get_my_progress_position(
  date, date, public.assessment_category
) from public, anon;

grant execute on function public.get_my_progress_position(
  date, date, public.assessment_category
) to authenticated;

comment on function public.get_my_progress_position(
  date, date, public.assessment_category
) is
  'Posisi dan rata-rata pribadi mahasantri dalam cabangnya. Hanya agregat, '
  'tanpa data santri lain.';
