-- Izinkan akses tabel aplikasi untuk publishable/anon key
grant usage on schema public to anon, authenticated;

grant select, insert, update, delete on table public.profil_toko to anon, authenticated;
grant select, insert, update, delete on table public.barang to anon, authenticated;
grant select, insert, update, delete on table public.transaksi to anon, authenticated;
grant select, insert, update, delete on table public.item_transaksi to anon, authenticated;

grant usage, select on sequence public.item_transaksi_id_seq to anon, authenticated;
