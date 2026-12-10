-- Rode este script no Supabase: SQL Editor > New query > Run

-- 1) Tabela com limites de tamanho (a segurança não pode depender só do navegador)
create table public.mensagens (
  id bigint generated always as identity primary key,
  nome text not null check (char_length(nome) between 1 and 40),
  mensagem text not null check (char_length(mensagem) between 1 and 280),
  identificador text not null check (char_length(identificador) between 1 and 128),
  criado_em timestamptz not null default now()
);

-- 2) Liga o RLS (Row Level Security)
alter table public.mensagens enable row level security;

-- 3) Visitantes (anon) só podem INSERIR, nunca ler a tabela direto
--    (assim o identificador fica protegido)
revoke all on public.mensagens from anon;
grant insert on public.mensagens to anon;

create policy "qualquer um pode enviar"
  on public.mensagens
  for insert
  to anon
  with check (true);

-- 4) O mural lê de uma view que NÃO inclui o identificador
create view public.mural as
  select id, nome, mensagem, criado_em
  from public.mensagens;

grant select on public.mural to anon;
