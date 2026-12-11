-- Remove campos retirados da identificação do quadro.
-- Os valores já existentes nessas colunas serão apagados.
alter table quadros
  drop column if exists tipo,
  drop column if exists fases,
  drop column if exists tensao,
  drop column if exists barramento,
  drop column if exists grau_protecao;
