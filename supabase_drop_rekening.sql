-- Hapus kolom rekening dari profil toko
alter table public.profil_toko drop column if exists rekening;
