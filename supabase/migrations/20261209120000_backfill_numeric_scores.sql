-- ============================================================================
-- RUMAH QUR'AN SALIMA
-- Migration 005: Backfill nilai numerik dari predikat/rubrik
-- ============================================================================
-- Rata-rata, peringkat, dan tren hanya menghitung assessments.numeric_score.
-- Sebelum form mewajibkan nilai numerik, banyak penilaian hanya menyimpan
-- predikat sehingga tidak pernah masuk statistik.
--
-- Migration ini mengisi nilai yang kosong dengan titik tengah rentang rubrik
-- kategori + predikat. Jika rubrik belum punya rentang nilai, dipakai nilai
-- tengah bawaan predikat. Nilai tetap dapat dikoreksi lewat aplikasi.
--
-- Trigger audit `assessments_audit_update_delete` menolak UPDATE tanpa alasan
-- koreksi (memang untuk mencegah koreksi manual tanpa jejak). Backfill ini
-- bukan koreksi pengguna, jadi trigger tersebut dimatikan sementara. Trigger
-- dinyalakan lagi di akhir blok, termasuk bila update gagal.
--
-- Jalankan setelah migration 001, 002, dan 003.
-- ============================================================================

do $$
begin
  execute 'alter table public.assessments disable trigger assessments_audit_update_delete';

  update public.assessments a
  set numeric_score = coalesce(
    (
      select round(((r.min_score + r.max_score) / 2)::numeric, 1)
      from public.assessment_rubrics r
      where r.category = a.category
        and r.predicate = a.predicate
        and r.min_score is not null
        and r.max_score is not null
      limit 1
    ),
    case a.predicate
      when 'Mumtaz' then 95::numeric
      when 'Jayyid Jiddan' then 85::numeric
      when 'Jayyid' then 75::numeric
      when 'Mengulang' then 35::numeric
    end
  )
  where a.numeric_score is null
    and a.predicate is not null;

  execute 'alter table public.assessments enable trigger assessments_audit_update_delete';
exception when others then
  execute 'alter table public.assessments enable trigger assessments_audit_update_delete';
  raise;
end;
$$;
