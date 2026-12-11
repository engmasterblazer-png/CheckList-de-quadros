-- Cole este arquivo inteiro em Supabase > SQL Editor > Run

create table montadores (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  ativo boolean not null default true,
  criado_em timestamptz not null default now()
);

create table responsaveis (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  ativo boolean not null default true,
  criado_em timestamptz not null default now()
);

create table checklist_modelo (
  id uuid primary key default gen_random_uuid(),
  categoria text not null,
  descricao text not null,
  ordem int not null default 0,
  ativo boolean not null default true
);

create table quadros (
  id uuid primary key default gen_random_uuid(),
  identificacao text not null,
  cliente text,
  obra text,
  tipo text,
  qtd_medidores int,
  fases text,
  tensao text,
  disjuntor_geral text,
  barramento text,
  grau_protecao text,
  data_montagem date,
  observacoes text,
  montador_id uuid references montadores(id),
  responsavel_id uuid references responsaveis(id),
  status text not null default 'Em andamento',
  criado_por text,
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

-- Cada quadro guarda uma cópia dos itens: se o modelo mudar depois,
-- o histórico dos quadros antigos continua intacto.
create table quadro_itens (
  id uuid primary key default gen_random_uuid(),
  quadro_id uuid not null references quadros(id) on delete cascade,
  categoria text not null,
  descricao text not null,
  ordem int not null default 0,
  feito boolean not null default false,
  feito_em timestamptz,
  feito_por text
);

create table quadro_arquivos (
  id uuid primary key default gen_random_uuid(),
  quadro_id uuid not null references quadros(id) on delete cascade,
  tipo text not null check (tipo in ('foto','pdf')),
  nome text not null,
  path text not null,
  criado_em timestamptz not null default now()
);

create index on quadro_itens (quadro_id);
create index on quadro_arquivos (quadro_id);

-- Segurança: só usuários logados acessam
alter table montadores enable row level security;
alter table responsaveis enable row level security;
alter table checklist_modelo enable row level security;
alter table quadros enable row level security;
alter table quadro_itens enable row level security;
alter table quadro_arquivos enable row level security;

create policy "logados" on montadores for all to authenticated using (true) with check (true);
create policy "logados" on responsaveis for all to authenticated using (true) with check (true);
create policy "logados" on checklist_modelo for all to authenticated using (true) with check (true);
create policy "logados" on quadros for all to authenticated using (true) with check (true);
create policy "logados" on quadro_itens for all to authenticated using (true) with check (true);
create policy "logados" on quadro_arquivos for all to authenticated using (true) with check (true);

-- Armazenamento privado de fotos e PDFs
insert into storage.buckets (id, name, public) values ('quadros', 'quadros', false)
on conflict (id) do nothing;

create policy "arquivos logados" on storage.objects for all to authenticated
  using (bucket_id = 'quadros') with check (bucket_id = 'quadros');

-- Checklist padrão inicial (edite à vontade depois, pela aba "Checklist padrão")
insert into checklist_modelo (categoria, descricao, ordem) values
('Estrutura e caixa', 'Caixa/gabinete conforme diagrama e sem amassados ou riscos', 10),
('Estrutura e caixa', 'Grau de proteção (IP) conforme especificado', 20),
('Estrutura e caixa', 'Placa de montagem, trilhos e fixações firmes', 30),
('Estrutura e caixa', 'Porta, dobradiças, fechadura e vedação funcionando', 40),
('Barramento e cabeamento', 'Barramento dimensionado e fixado conforme projeto', 110),
('Barramento e cabeamento', 'Bitola dos condutores conforme diagrama', 120),
('Barramento e cabeamento', 'Cores dos condutores corretas (fase, neutro, terra)', 130),
('Barramento e cabeamento', 'Terminais e conexões com aperto/torque conferido', 140),
('Barramento e cabeamento', 'Cabos organizados em canaletas, sem esforço nas conexões', 150),
('Proteção', 'Disjuntor geral conforme especificado', 210),
('Proteção', 'Disjuntores dos medidores com calibres corretos', 220),
('Proteção', 'DPS instalado (quando previsto)', 230),
('Proteção', 'Aterramento do quadro e das partes metálicas', 240),
('Medidores', 'Bases/medidores instalados e alinhados', 310),
('Medidores', 'Ligação das bobinas de tensão e corrente conferida', 320),
('Medidores', 'Lacres e espaço para selos da concessionária', 330),
('Identificação', 'Cada unidade identificada na placa e no disjuntor', 410),
('Identificação', 'Etiquetas de condutores e circuitos conforme diagrama', 420),
('Identificação', 'Placa de identificação do quadro afixada', 430),
('Teste final', 'Inspeção visual geral sem objetos soltos ou sujeira', 510),
('Teste final', 'Continuidade e isolamento testados', 520),
('Teste final', 'Montagem confere com o diagrama (PDF anexado)', 530),
('Teste final', 'Fotos do quadro montado anexadas', 540);
