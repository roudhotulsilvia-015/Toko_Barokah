-- Database schema for Toko Barokah POS

create table if not exists public.profil_toko (
  id text primary key,
  nama_toko text not null,
  nama_pemilik text,
  alamat text,
  no_telp text,
  updated_at timestamptz default now()
);

create table if not exists public.barang (
  id text primary key,
  kode text unique not null,
  nama text not null,
  harga integer not null default 0,
  stok integer not null default 0,
  foto_url text,
  updated_at timestamptz default now()
);

create table if not exists public.transaksi (
  id text primary key,
  tanggal timestamptz not null,
  metode_bayar text not null,
  total integer not null default 0,
  uang_diterima integer not null default 0,
  kembalian integer not null default 0,
  kasir text,
  created_at timestamptz default now()
);

create table if not exists public.item_transaksi (
  id bigint generated always as identity primary key,
  transaksi_id text not null references public.transaksi(id) on delete cascade,
  kode text,
  nama text not null,
  harga integer not null,
  jumlah integer not null
);

alter table public.profil_toko disable row level security;
alter table public.barang disable row level security;
alter table public.transaksi disable row level security;
alter table public.item_transaksi disable row level security;

insert into public.profil_toko (id, nama_toko, nama_pemilik, alamat, no_telp)
values ('utama', 'Toko Barokah', 'Ibu Sulihah', 'Malang, Jawa Timur', '081234567890')
on conflict (id) do nothing;

insert into public.barang (id, kode, nama, harga, stok) values
('1', 'BRG001', 'Beras Pandan Wangi 5kg', 75000, 20),
('2', 'BRG002', 'Minyak Goreng 2L', 34000, 15),
('3', 'BRG003', 'Gula Pasir 1kg', 16000, 30),
('4', 'BRG004', 'Telur Ayam 1kg', 28000, 10),
('5', 'BRG005', 'Kecap Manis 520ml', 21000, 25)
on conflict (id) do nothing;
